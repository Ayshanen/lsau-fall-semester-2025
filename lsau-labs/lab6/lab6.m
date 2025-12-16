close all;
s = tf('s');

% --- Замените на свои передаточные функции ---
W1 = (s - 3)/(s^2 + 9*s + 3);
W2 = (10*s^2-2*s+0.1)/(10*s^3-20*s^2+8*s);

% --- Коэффициенты усиления ---
k_values = [1, 3, 5, 10];


w = -10000:0.1:10000;

%% --- Годографы Найквиста для W1 ---
figure; hold on; grid on;
title('Годограф Найквиста W_1');
for k = k_values
    G = k * W1;
    nyquist(G);
end
legend("k=1","k=3","k=5","k=10");


%% --- Годографы Найквиста для W2 ---
figure; hold on; grid on;
title('Годограф Найквиста W_2');
for k = k_values
    G = k * W2;
    nyquist(G);
end
legend("k=1","k=3","k=5","k=10");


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
taus = [0, 0.5];   % значения запаздывания

systems = {W3, W4};
names   = {'W3(s)', 'W4(s)'};

for idx = 1:2
    W = systems{idx};
    fprintf("\n============================\n");
    fprintf("Анализ системы %s\n", names{idx});
    fprintf("============================\n");

    % --- График Найквиста ---
    figure;
    hold on; grid on;
    title(['Годограф Найквиста для ', names{idx}, ' при разных \tau']);
    xlabel('Re'); ylabel('Im');
    
    phaseMargins = zeros(size(taus));

    for i = 1:length(taus)
        tau = taus(i);

        % передаточная функция с запаздыванием
        Wtau =  W * exp(-tau * s);

        % построение Найквиста
        nyquist(Wtau);
        
        % вычисление запаса устойчивости по фазе
        [Gm, Pm, Wcg, Wcp] = margin(Wtau);
        phaseMargins(i) = Pm;
        
        fprintf("tau = %.2f  →  Запас устойчивости по фазе Pm = %.2f°\n", tau, Pm);
    end

    hold off;

    % --- Степ-реакции ---
    figure;
    hold on; grid on;
    title(['Переходные характеристики (step) для ', names{idx}]);
    xlabel('t'); ylabel('Amplitude');

    for i = 1:length(taus)
        tau = taus(i);

        % TF с запаздыванием
        Wtau = W * exp(-tau * s);

        % step response
        [y, t] = step(Wtau, 10);
        plot(t, y, 'DisplayName', ['\tau = ', num2str(tau)]);
    end

    legend show;
    hold off;
end