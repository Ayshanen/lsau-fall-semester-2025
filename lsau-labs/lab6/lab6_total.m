close all;
s = tf('s');
set(0, 'DefaultFigurePosition', [200 200 1400 700]);

% === Пример — подставьте свои функции ===
a_1 = 1;
a_2 = 2;
a_3 = -3;
a_4 = 2+5j;
a_5 = 2-5j;
W1 = (10 * (s + 5) * (s + 6) * (s - 7) * (s - 8))/((s-a_1) * (s-a_2) * (s-a_3) * ((s-2)^2+25));

b_1 = -1+2j;
b_2 = -1-2j;
b_3 = -3;
b_4 = -4;
b_5 = -2;

W2 = (10  * (s + 8) * (s + 6) * (s - 7) * (s - 8))/((s-b_1) * (s-b_2) * (s-b_3) * (s-b_4) * (s-b_5));

W3 = (100 * (s+3) * (s+4) * (s+5) * (s+6))/((s-1-2j) * (s-1+2j) * (s-2) * (s-3) * (s+1));

systems = {W1, W2, W3};
names = {'W_1(s)', 'W_2(s)', 'W_3(s)'};

k = [1, 1, 1];   % коэффициент усиления для замкнутой системы

for i = 1:3
    W = systems{i};

    % Полюса и нули разомкнутой системы
    p_open = pole(W);
    z_open = zero(W);

    % Замкнутая система
    W_closed = feedback(k(i)*W, 1);
    p_closed = pole(W_closed);

    %% === Карта полюсов и нулей ===
    figure;

    % ---- Полюса ----
    subplot(1,2,1); hold on;
    plot(real(p_open), imag(p_open), 'rx', 'MarkerSize', 12, 'LineWidth', 3);
    plot(real(p_closed), imag(p_closed), 'bo', 'MarkerSize', 8, 'LineWidth', 3);
    xline(0,'k--','LineWidth',2);

    re_all = [real(p_open); real(p_closed)];
    im_all = [imag(p_open); imag(p_closed)];
    re_range = max(re_all)-min(re_all);
    im_range = max(im_all)-min(im_all);

    xlim([min(re_all)-0.1*re_range, max(re_all)+0.1*re_range]);
    ylim([min(im_all)-0.1*im_range, max(im_all)+0.1*im_range]);

    xlabel('Re(s)'); ylabel('Im(s)');
    grid on; axis equal;
    title(['Полюса системы ', names{i}]);
    legend('Разомкнутая','Замкнутая','Location','best');

    % ---- Нули ----
    subplot(1,2,2); hold on;
    if ~isempty(z_open)
        plot(real(z_open), imag(z_open), 'gs', 'MarkerSize', 10, 'LineWidth', 2);
        xlim([min(real(z_open))-1, max(real(z_open))+1]);
        ylim([min(imag(z_open))-1, max(imag(z_open))+1]);
    else
        xlim([-1 1]); ylim([-1 1]);
    end

    xlabel('Re(s)'); ylabel('Im(s)');
    grid on; axis equal;
    title(['Нули системы ', names{i}]);


    %% === Найквист с увеличенной толщиной ===
    figure; hold on; grid on;
    [re,im,w] = nyquist(W, logspace(-3,5,2000));

    h1 = plot(squeeze(re), squeeze(im), 'LineWidth', 2);
    h2 = plot(squeeze(re), -squeeze(im), 'LineWidth', 2);

    xlabel('Re(G(j\omega))'); ylabel('Im(G(j\omega))');
    title(['Годограф Найквиста ', names{i}]);


    %% === Bode ===
    w = logspace(-2, 4, 5000);
    [mag, phase, wout] = bode(W, w);

    mag = squeeze(mag);
    phase = squeeze(phase);

    figure;
    subplot(2,1,1);
    semilogx(wout, 20*log10(mag), 'LineWidth', 1.6); grid on;
    ylabel('Magnitude (dB)');
    title(['Bode-графики ', names{i}]);

    % Поиск пересечений 0 dB
    idx = find((20*log10(mag(1:end-1))>0) & (20*log10(mag(2:end))<0));
    w_cut = [];
    for j = 1:length(idx)
        x1 = wout(idx(j)); x2 = wout(idx(j)+1);
        y1 = 20*log10(mag(idx(j)));
        y2 = 20*log10(mag(idx(j)+1));
        w_cross = x1 + (x2-x1)*(0 - y1)/(y2-y1);
        w_cut(end+1) = w_cross;
        xline(w_cross,'r--','LineWidth',1.4);
    end

    subplot(2,1,2);
    semilogx(wout, phase, 'LineWidth', 1.6); grid on;
    ylabel('Phase'); xlabel('\omega');
    for wc = w_cut
        xline(wc,'r--','LineWidth',1.4);
    end


    %% === Переходные характеристика разомкнутой и замкнутой ===
    figure; hold on;
    stepplot(W, 'b');    % разомкнутая
    stepplot(W_closed, 'r'); % замкнутая
    set(findall(gcf,'Type','line'),'LineWidth',2);
    grid on;
    title(['Переходные характеристики ', names{i}]);
    legend('Разомкнутая','Замкнутая');
    xlabel('t'); ylabel('y(t)');


    %% === Вывод частот среза ===
    if isempty(w_cut)
        fprintf("\nДля %s: 0 dB не пересекается.\n", names{i});
    else
        fprintf("\nДля %s частоты среза:\n", names{i});
        disp(w_cut.');
    end

    %%
    fprintf("-----------------------------------------\n");

end



%% ============================================================
%% --- Найквист и переходные характеристики для W1 и W2 ---
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

W1 = (s - 3)/(s^2 + 9*s + 3);
W2 = (10*s^2-2*s+0.1)/(10*s^3-20*s^2+8*s);

k_values = [1 3 5 0.5];

%% === Найквист W1 ===
figure; hold on; grid on;
title('Годограф Найквиста W_1');

for k = k_values
    G = k * W1;

    nyquist(G);    % обычный вызов
    h = findobj(gca, 'Type', 'line');     % НАДЁЖНО получить все кривые
    set(h, 'LineWidth', 2);               % увеличить толщину всех линий в оси
end

legend("k=1","k=3","k=5","k=10");



%% === Переходные W1 ===
figure; title('Переходные для W_1'); hold on; grid on;
for k = k_values
    Wc = feedback(k*W1, 1);
    step(W1, 10); step(Wc, 10);
end
legend("W1 open","W1 closed k1","W1 open","W1 closed k3","W1 open","W1 closed k5","W1 open","W1 closed k10");



%% === Найквист W2 ===
figure; hold on; grid on;
title('Годограф Найквиста W_2');

for k = k_values
    G = k * W2;

    nyquist(G);
    h = findobj(gca, 'Type', 'line');
    set(h, 'LineWidth', 2);
end

legend("k=1","k=3","k=5","k=10");


%% === Переходные W2 ===
figure; title('Переходные для W_2'); hold on; grid on;
for k = k_values
    Wc = feedback(k*W2, 1);
    step(W2, 10); step(Wc, 10);
end
legend("W2 open","W2 closed k1","W2 open","W2 closed k3","W2 open","W2 closed k5","W2 open","W2 closed k10");



%% --- Подсчёт количества неустойчивых полюсов ---
fprintf("\n--- Устойчивость W1 ---\n");
for k = k_values
    T = feedback(k * W1, 1);
    unstable = sum(real(pole(T)) > 0);
    fprintf("k=%g → неустойчивых полюсов: %d\n", k, unstable);
end

fprintf("\n--- Устойчивость W2 ---\n");
for k = k_values
    T = feedback(k * W2, 1);
    unstable = sum(real(pole(T)) > 0);
    fprintf("k=%g → неустойчивых полюсов: %d\n", k, unstable);
end


%% === ДОПОЛНЕННЫЙ БЛОК ===
%% --- Запасы устойчивости по амплитуде и фазе для W1 и W2 ---
fprintf("\n=============================\n");
fprintf("   Запасы устойчивости GM/PM\n");
fprintf("=============================\n\n");

% --- W1 ---
[GM1, PM1, Wcg1, Wcp1] = margin(W1);   % классическая команда
AM1 = allmargin(W1);                   % расширенный анализ

fprintf("W1:\n");
fprintf("  Gain Margin (GM):          %g (линейный)  = %.2f dB\n", GM1, 20*log10(GM1));
fprintf("  Phase Margin (PM):         %.2f deg\n", PM1);
fprintf("  Частота пересечения ампл.: %.3f rad/s\n", Wcg1);
fprintf("  Частота пересечения фазы:  %.3f rad/s\n", Wcp1);
fprintf("  Критический k (по GM):     %g\n\n", AM1.GainMargin);


% --- W2 ---
[GM2, PM2, Wcg2, Wcp2] = margin(W2);
AM2 = allmargin(W2);

fprintf("W2:\n");
fprintf("  Gain Margin (GM):          %g (линейный)  = %.2f dB\n", GM2, 20*log10(GM2));
fprintf("  Phase Margin (PM):         %.2f deg\n", PM2);
fprintf("  Частота пересечения ампл.: %.3f rad/s\n", Wcg2);
fprintf("  Частота пересечения фазы:  %.3f rad/s\n", Wcp2);
fprintf("  Критический k (по GM):     %g\n\n", AM2.GainMargin);


W3 = (5*s+10)/(s^2+4);  
W4 = (8*s^2+4*s-12)/(10*s^2-10*s+18);

% ====== Параметры ======
taus = [0, 0.5, .25, .75, 1];   % значения запаздывания

systems = {W3, W4};
names   = {'W3(s)', 'W4(s)'};

for idx = 1:2
    W = systems{idx};
    fprintf("\n============================\n");
    fprintf("Анализ системы %s\n", names{idx});
    fprintf("============================\n");

    % --- График Найквиста ---
    figure; hold on; grid on;
    title(['Годограф Найквиста для ', names{idx}, ' при разных \tau']);
    xlabel('Re'); ylabel('Im');

    phaseMargins = zeros(size(taus));

    for i = 1:length(taus)
        tau = taus(i);

        % передаточная функция с запаздыванием
        Wtau =  W * exp(-tau * s);

        % --- Построение Найквиста вручную для увеличенной толщины линии ---
        [re, im, ~] = nyquist(Wtau, linspace(-1000,1000,1000000));
        plot(squeeze(re), squeeze(im), 'LineWidth', 2);      % положительная часть
        plot(squeeze(re), -squeeze(im), 'LineWidth', 2);     % зеркальное отображение

        % вычисление запаса устойчивости по фазе
        [Gm, Pm, Wcg, Wcp] = margin(Wtau);
        phaseMargins(i) = Pm;

        fprintf("tau = %.2f  →  Запас устойчивости по фазе Pm = %.2f°\n", tau, Pm);
    end

    % --- Добавление метки для точки (-1,0) ---
    plot(-1, 0, 'ko', 'MarkerSize', 8, 'LineWidth', 2); % точка
    %text(-1+0.05, 0.05, '(-1,0)', 'FontSize', 12, 'FontWeight', 'bold'); % подпись

    hold off;

    % --- Степ-реакции ---
    figure; hold on; grid on;
    title(['Переходные характеристики (step) для ', names{idx}]);
    xlabel('t'); ylabel('Amplitude');

    for i = 1:length(taus)
        tau = taus(i);

        % TF с запаздыванием
        Wtau = W * exp(-tau * s);

        % step response
        [y, t] = step(Wtau, 10);
        plot(t, y, 'DisplayName', ['\tau = ', num2str(tau)], 'LineWidth',3);
    end

    legend show;
    hold off;
end
