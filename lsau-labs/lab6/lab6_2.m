close all;
s = tf('s');

% === Пример — подставьте свои функции ===
a_1 = 1;
a_2 = 2;
a_3 = -3;
a_4 = 2+5j;
a_5 = 2-5j;
W1 = (10 * (s + 5) * (s + 4) * (s + 6) * (s - 7) * (s - 8))/((s-a_1) * (s-a_2) * (s-a_3) * ((s-2)^2+25));

b_1 = -1+2j;
b_2 = -1-2j;
b_3 = -3;
b_4 = -4;
b_5 = -2;

W2 = (10 * (s + 5) * (s + 8) * (s + 6) * (s - 7) * (s - 8))/((s-b_1) * (s-b_2) * (s-b_3) * (s-b_4) * (s-b_5));


W3 = (10 * (s+2) * (s+3) * (s+4) * (s+5) * (s+6))/((s-1-2j) * (s-1+2j) * (s-2) * (s-3) * (s+1));

systems = {W1, W2, W3};
names = {'W_1(s)', 'W_2(s)', 'W_3(s)'};

k = [1, 1, 1];   % коэффициент усиления для замкнутой системы

for i = 1:3
    W = systems{i};

    % Полюса разомкнутой системы
    p_open = pole(W);

    % Полюса замкнутой системы
    W_closed = feedback(k(i)*W, 1);
    p_closed = pole(W_closed);

    % === Построение ===
    figure; hold on;

    % Разомкнутая
    plot(real(p_open), imag(p_open), 'rx', 'MarkerSize', 12, 'LineWidth', 2);

    % Замкнутая
    plot(real(p_closed), imag(p_closed), 'bo', 'MarkerSize', 8, 'LineWidth', 2);
    xline(0, 'LineWidth', 3, 'LineStyle','--');
    grid on;
    xlabel('Re(s)');
    ylabel('Im(s)');
    title(['Полюса разомкнутой и замкнутой систем для ', names{i}]);

    legend('Разомкнутая система', 'Замкнутая система (k=1)', ...
           'Location', 'best');

    axis equal;
end