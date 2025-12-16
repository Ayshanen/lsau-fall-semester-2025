close all;
clear; clc;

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

    %% 1) ЛАЧХ (Bode Magnitude)
    figure(fig_num); fig_num = fig_num + 1;
    plot(w, 20*log10(mag), 'LineWidth',2,'Color',colors_num(k,:)); hold on;
    plot(w, analytical_mag_dB{k}(w), '--','LineWidth',2,'Color',colors_anal(k,:));
    set(gca,'XScale','log','FontSize',12); grid on;
    xlabel('\omega, rad/s'); ylabel('Magnitude, dB');
    title(['ЛАЧХ - Система ', num2str(k)]);
    legend('Числ.', 'Аналит.');

    %% 2) ЛФЧХ (Bode Phase)
    figure(fig_num); fig_num = fig_num + 1;
    plot(w, phase, 'LineWidth',2,'Color',colors_num(k,:)); hold on;
    plot(w, analytical_phase_Bode{k}(w), '--','LineWidth',2,'Color',colors_anal(k,:));
    set(gca,'XScale','log','FontSize',12); grid on;
    xlabel('\omega, rad/s'); ylabel('Phase, deg');
    title(['ЛФЧХ - Система ', num2str(k)]);
    legend('Числ.', 'Аналит.');

    %% 3) АЧХ (Amplitude Response, линейная шкала)
    figure(fig_num); fig_num = fig_num + 1;
    plot(w, mag, 'LineWidth',2,'Color',colors_num(k,:)); hold on;
    plot(w, analytical_mag{k}(w), '--','LineWidth',2,'Color',colors_anal(k,:));
    grid on;
    xlabel('\omega, rad/s'); ylabel('|H(j\omega)|');
    title(['АЧХ - Система ', num2str(k)]);
    % Ограничиваем X под диапазон значимых значений
    mag_thresh = 0.05*max(mag); idx = mag >= mag_thresh;
    xlim([min(w(idx)), max(w(idx))]);
    legend('Числ.', 'Аналит.');

    %% 4) ФЧХ (Phase Response, линейная шкала)
    figure(fig_num); fig_num = fig_num + 1;
    plot(w, phase, 'LineWidth',2,'Color',colors_num(k,:)); hold on;
    plot(w, analytical_phase{k}(w), '--','LineWidth',2,'Color',colors_anal(k,:));
    grid on;
    xlabel('\omega, rad/s'); ylabel('Phase, deg');
    title(['ФЧХ - Система ', num2str(k)]);
    xlim([min(w(idx)), max(w(idx))]);
    legend('Числ.', 'Аналит.');
end


