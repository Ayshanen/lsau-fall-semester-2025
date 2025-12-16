close all;
clear; clc;
set(0, 'DefaultFigurePosition', [200 200 900 700]);
figure_width  = 900;   % px
figure_height = 700;   % px
figure_pos = [100 100 figure_width figure_height];

%% === Частотная сетка ===
w = logspace(-2, 3, 10000); % 0.1 … 1000 рад/с

%% 

k_m = 0.38;
k_e = 0.38;
J = 0.0027;
R = 4.614;
L = 1.0216;
C = 291 * 10^-6;

m = 32;
k_4 = 253;

R_1 = 1108;
R_2 = 18841;

K_1 = 1 / k_e;
T_1 = J * R / (k_m * k_e);

K_2 = 1 / k_e;
T_2 = sqrt(J * L / (k_m * k_e));
ksi = (R / 2 / L) * T_2;

K_3 = 1 / C;

K_4 = 1 / k_4;
T_4 = sqrt(m / k_4);

T_5 = R_2 * C;
K_5 = 1 / (R_2 * C);

omega_n = 1 / T_2;
omega_d = omega_n * sqrt(1-ksi^2);

%% === Список передаточных функций ===
num_list = {
    [K_1], [K_2], [K_3], [K_4], [K_5*R_2*C K_5]
};
den_list = {
    [T_1 1], [T_2^2 2*T_2*ksi 1], [1 0], [T_4^2 0 1], [1 0]
};

n_sys = length(num_list);

%% === Аналитические характеристики (массивы функций) ===
% Для каждой системы: массивы функций handle для АЧХ, ФЧХ, ЛАЧХ, ЛФЧХ
% Пример: для 5 систем (заполните свои аналитические формулы)
analytical_mag = {@(w) K_1 ./ sqrt(1+w.^2 .* T_1^2) , @(w) (1/k_e)./sqrt((1-T_2^2.*w.^2).^2+4*ksi^2*T_2^2*w.^2), @(w) K_3./w, @(w) abs(K_4./(1-w.^2 .* T_4^2)), @(w) K_5.*sqrt(T_5^2+1./w.^2)};
analytical_phase = {@(w) -atand(w.* T_1), @(w) atan2(-2*ksi*T_2.*w,1-T_2^2.*w.^2)/pi*180, @(w) (-90) * (1 + w.*0), @(w) atan2(-0, K_4./(1-w.^2.*T_4^2)) * 180 / pi, @(w) atan(-1./w./T_5) * 180 / pi};
analytical_mag_dB = {@(w) 20*log10(K_1 ./ sqrt(1+w.^2*T_1^2)), @(w) 20*log10((1/k_e)./sqrt((1-T_2^2.*w.^2).^2+4*ksi^2*T_2^2*w.^2)), @(w) 20*log10(K_3./w), @(w) 20*log10(abs(K_4./(1-w.^2 .* T_4^2))), @(w) 20*log10(K_5.*sqrt(T_5^2+1./w.^2))};
analytical_phase_Bode = analytical_phase; % используем те же для ЛФЧХ

%% === Аналитические импульсные и переходные характеристики ===
analytical_impulse = {
    @(t) K_1/T_1 * exp(-t/T_1), ...                              % 1st order
    @(t) K_2*omega_n^2./omega_d.*exp(-ksi * omega_n .* t).*sin(omega_d .* t), ...          % 2nd order
    @(t) K_3*ones(size(t)), ...                                  % Integrator impulse -> K3*δ(t), but δ ≈ large peak, so omit
    @(t) K_4/T_4 * sin(t/T_4), ...                               % Oscillator impulse
    @(t)  K_5 + t * 0                                  % 1st order (high-pass eq.)
};

analytical_step = {
    @(t) K_1*(1 - exp(-t/T_1)), ...                              % 1st order
    @(t) 1/k_e*(1 - 1/sqrt(1-ksi^2)*exp(-ksi*t/T_2).* ...
        (sin(t/T_2*sqrt(1-ksi^2)+atan(sqrt(1-ksi^2)/ksi)))), ... % 2nd order
    @(t) K_3*t, ...                                              % Integrator step
    @(t) K_4*(1 - cos(t/T_4)), ...                               % Oscillator step
    @(t) K_5*(T_5+t)                                   % 1st order
};

%% === Цвета ===
colors_num = lines(n_sys); % для численных
colors_anal = autumn(n_sys); % для аналитических

fig_num = 1;

%% === Основной цикл по системам ===
for k = 1:n_sys
    sys = tf(num_list{k}, den_list{k});
    [mag, phase] = bode(sys, w);
    mag = squeeze(mag);
    phase = squeeze(phase);

    %% === 1+2) ЛАЧХ + АЧХ в одном рисунке ===
    figure(fig_num); fig_num = fig_num + 1;

    % --- ЛАЧХ ---
    subplot(2,1,2);
    plot(w, 20*log10(mag), 'LineWidth',3); hold on;
    plot(w, analytical_mag_dB{k}(w), '--','LineWidth',3);
    set(gca,'XScale','log','FontSize',12); grid on;
    ylabel('Амплитуда, дБ');
    title(['Система ', num2str(k), ', ЛАЧХ']);
    legend('Моделирование', 'Аналитика');
    yl = ylim;                       % текущие пределы
    dy = (yl(2) - yl(1)) * 0.05;     % отступ сверху и снизу = 5%
    
    ylim([yl(1)-dy, yl(2)+dy]);
    % --- АЧХ ---
    subplot(2,1,1);
    plot(w, mag, 'LineWidth',3); hold on;
    plot(w, analytical_mag{k}(w), '--','LineWidth',3);
    grid on;
    xlabel('\omega, рад/с'); ylabel('A(\omega)');
    yl = ylim;                       % текущие пределы
    dy = (yl(2) - yl(1)) * 0.05;     % отступ сверху и снизу = 5%
    
    ylim([yl(1)-dy, yl(2)+dy]);    
    % Ограничиваем X под диапазон значимых значений
    mag_thresh = 0.05*max(mag); 
    idx = mag >= mag_thresh;
    xlim([min(w(idx)), max(w(idx))]);

    title(['Система ', num2str(k), ', АЧХ']);
    legend('Моделирование', 'Аналитика');


    %% === 3+4) ЛФЧХ + ФЧХ в одном рисунке ===
    figure(fig_num); fig_num = fig_num + 1;

    % --- ЛФЧХ ---
    subplot(2,1,2);
    plot(w, phase, 'LineWidth',3); hold on;
    plot(w, analytical_phase_Bode{k}(w), '--','LineWidth',3);
    set(gca,'XScale','log','FontSize',12); grid on;
    ylabel('Фаза, \degree');
    title(['Система ', num2str(k), ', ЛФЧХ']);
    legend('Моделирование', 'Аналитика');
    yl = ylim;                       % текущие пределы
    dy = (yl(2) - yl(1)) * 0.05;     % отступ сверху и снизу = 5%
    
    ylim([yl(1)-dy, yl(2)+dy]);
    % --- ФЧХ ---
    subplot(2,1,1);
    plot(w, phase, 'LineWidth',3); hold on;
    plot(w, analytical_phase{k}(w), '--','LineWidth',3);
    grid on;
    xlabel('\omega, рад/с'); ylabel('Фаза, \degree');
    xlim([min(w(idx)), max(w(idx))]);
    yl = ylim;                       % текущие пределы
    dy = (yl(2) - yl(1)) * 0.05;     % отступ сверху и снизу = 5%
    
    ylim([yl(1)-dy, yl(2)+dy]);
    title(['Система ', num2str(k), ', ФЧХ']);
    legend('Моделирование', 'Аналитика');
        %% === 5) Весовая функция (импульсная характеристика) ===
    figure(fig_num); fig_num = fig_num + 1;
    [y_imp, t_imp] = impulse(sys, 0:0.001:5);
    plot(t_imp, y_imp, 'LineWidth',3); hold on;

    % Аналитическая импульсная
    t_a = linspace(0, max(t_imp), 2000);
    plot(t_a, analytical_impulse{k}(t_a), '--', ...
        'LineWidth',3);

    grid on;
    xlabel('t, с'); ylabel('y(t)');
    title(['Весовая функция, система ', num2str(k)]);
    legend('Моделирование', 'Аналитика');
    yl = ylim;                       % текущие пределы
    dy = (yl(2) - yl(1)) * 0.05;     % отступ сверху и снизу = 5%
    
    ylim([yl(1)-dy, yl(2)+dy]);
    %% === 6) Переходная функция ===
    figure(fig_num); fig_num = fig_num + 1;
    [y_step, t_step] = step(sys, 0:0.001:5);
    plot(t_step, y_step, 'LineWidth',3); hold on;

    % Аналитический отклик
    t_a = linspace(0, max(t_step), 2000);
    plot(t_a, analytical_step{k}(t_a), '--', ...
        'LineWidth',3);

    grid on;
    xlabel('t, с'); ylabel('y(t)');
    title(['Переходная функция, система ', num2str(k)]);
    legend('Моделирование', 'Аналитика');
    yl = ylim;                       % текущие пределы
    dy = (yl(2) - yl(1)) * 0.05;     % отступ сверху и снизу = 5%
    
    ylim([yl(1)-dy, yl(2)+dy]);

end


