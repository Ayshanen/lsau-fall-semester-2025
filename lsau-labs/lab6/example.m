clear;
s = tf('s');

W3 = (5*s+10)/(s^2+4); 
W4 = (8*s^2+4*s-12)/(10*s^2-10*s+18);
w = -1000:0.01:1000;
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
        Wtau =  exp(-tau * s) * W;

        % построение Найквиста
        nyquist(Wtau, w);
        
        % вычисление запаса устойчивости по фазе
        [Gm, Pm, Wcg, Wcp] = margin(Wtau);
        phaseMargins(i) = Pm;
        
        fprintf("tau = %.2f  →  Запас устойчивости по фазе Pm = %.2f°\n", tau, Pm);
    end

    hold off;
end