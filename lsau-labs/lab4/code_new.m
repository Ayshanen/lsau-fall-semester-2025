close all;
width  = 500 ; % Width of figure
height = 500 ; % Height of figure (by default in pixels)


time_max = 10;

a0 = -4;
a1 = 3;
a2 = 1;
k0 = -5;
k1 = 1;
T = 0.0001;

k = 0.5;
v = 1;
A = 1;
a = 0.4;
k_p = 0;
k_i = 0;
omega = 0.4;
T_array = [0.6 0.1 0.01];


out = sim("lab4.slx");

time = out.y_open1.Time;

fig = figure(1);
set(fig, 'Position',[0 0 width height]);
hold on;
plot(out.y_open1.Time, out.y_open1.Data, 'LineWidth',3);
plot(out.y_open2.Time, out.y_open2.Data, 'LineWidth',3 , 'LineStyle','--');
grid on;
legend('Базовая структурная схема', 'Схема с передаточной функцией');
xlabel('Время, с');
ylabel('y(t)', 'Interpreter','latex');
title('Разомкнутая схема');

fig = figure(2);
set(fig, 'Position',[0 0 width height]);
hold on;
plot(out.y_reg1.Time, out.y_reg1.Data, 'LineWidth',3);
plot(out.y_reg2.Time, out.y_reg2.Data, 'LineWidth',3, 'LineStyle','--');
grid on;
xlabel('Время, с');
ylabel('y(t)', 'Interpreter','latex');
title('Схема с ПД регулятором');
legend('Базовая структурная схема', 'Схема с передаточной функцией');


fig = figure(11);
set(fig, 'Position',[0 0 width height]);
hold on;
for i =1:3
    T = T_array(i);
    out = sim("lab4.slx");
    plot(out.y_task2.Time, out.y_task2.Data, 'LineWidth',3, 'DisplayName', sprintf('T=%.2f', T));
    %plot(out.y_reg2.Time, out.y_task2.Data, 'LineWidth',3, 'LineStyle','--');
    grid on;
    xlabel('Время, с');
    ylabel('y(t)', 'Interpreter','latex');
    title('Схема с ПД регулятором');
    
end
plot(out.y_reg2.Time, out.y_reg2.Data, 'LineWidth',3, 'LineStyle','--', 'DisplayName', 'Блок Derivative');
legend('Interpreter','latex');


k_array = [1, 5, 20];


target_const_label  = sprintf('g(t) = %.0f', A);
target_linear_label = sprintf('g(t) = %.0f t', v);
target_quad_label   = sprintf('g(t) = %.1f t^2', a);
target_sin_label    = sprintf('g(t) = %.0f sin(%.1f·t)', A, omega);


%% ================== П-регулятор ==================
fig = figure(3);
set(fig, 'Position',[0 0 width height]);
sgtitle('П-регулятор');

subplot(2,1,1); hold on; title('Постоянное воздействие'); grid on;
subplot(2,1,2); hold on; title('Линейное воздействие'); grid on;

for i = 1:3
    k = k_array(i);
    out = sim("lab4.slx");

    subplot(2,1,1);
    plot(out.y_task3_const.Time, out.y_task3_const.Data, 'LineWidth',2, ...
         'DisplayName', sprintf('k=%.0f', k));
    xlabel('Время, с');
    ylabel('y(t)', 'Interpreter','latex');
    subplot(2,1,2);
    plot(out.y_task3_linear.Time, out.y_task3_linear.Data, 'LineWidth',2, ...
         'DisplayName', sprintf('k=%.0f', k));
    xlabel('Время, с');
    ylabel('y(t)', 'Interpreter','latex');
end

subplot(2,1,1);
yline(A, 'k--', 'LineWidth',2, 'DisplayName', target_const_label);
legend('show','Location','best');

subplot(2,1,2);
time = out.y_task3_linear.Time;
plot(time, v.*time, 'k--','LineWidth',2,'DisplayName', target_linear_label);
legend('show','Location','best');


%% ================== И-регулятор ==================
fig = figure(4);
time_max = 50;
set(fig, 'Position',[0 0 width height]);
sgtitle('И-регулятор');

subplot(3,1,1); hold on; title('Постоянное воздействие'); grid on;
subplot(3,1,2); hold on; title('Линейное воздействие'); grid on;
subplot(3,1,3); hold on; title('Квадратичное воздействие'); grid on;
k_array = [0.1, 0.5, 1];
for i = 1:3
    k = k_array(i);
    out = sim("lab4.slx");

    subplot(3,1,1);
    plot(out.y_task4_const.Time, out.y_task4_const.Data, 'LineWidth',2, ...
         'DisplayName', sprintf('k=%.1f', k));
    xlabel('Время, с');
    ylabel('y(t)', 'Interpreter','latex');
    subplot(3,1,2);
    plot(out.y_task4_linear.Time, out.y_task4_linear.Data, 'LineWidth',2, ...
         'DisplayName', sprintf('k=%.1f', k));
    xlabel('Время, с');
    ylabel('y(t)', 'Interpreter','latex');
    subplot(3,1,3);
    plot(out.y_task4_parabolic.Time, out.y_task4_parabolic.Data, 'LineWidth',2, ...
         'DisplayName', sprintf('k=%.1f', k));
    xlabel('Время, с');
    ylabel('y(t)', 'Interpreter','latex');
end

subplot(3,1,1);
yline(A, 'k--', 'LineWidth',2,'DisplayName',target_const_label);
legend('show','Location','best');

subplot(3,1,2);
time = out.y_task4_linear.Time;
plot(time, v.*time, 'k--','LineWidth',2,'DisplayName',target_linear_label);
legend('show','Location','best');

subplot(3,1,3);
time = out.y_task4_parabolic.Time;
plot(time, a.*time.^2, 'k--','LineWidth',2,'DisplayName',target_quad_label);
legend('show','Location','best');


%% ================== ПИ-регулятор ==================

k_p_array = [1, 1, 2, 2];
k_i_array = [1, 2, 1, 2];

% Размеры окна


% Основная фигура — выход системы
fig = figure(5);
set(fig, 'Position', [0 0 width height]);
sgtitle('ПИ-регулятор');

subplot(3,1,1); hold on; title('Постоянное воздействие'); grid on;
subplot(3,1,2); hold on; title('Линейное воздействие'); grid on;
subplot(3,1,3); hold on; title('Гармоническое воздействие'); grid on;

for i = 1:4
    k_p = k_p_array(i);
    k_i = k_i_array(i);
    out = sim("lab4.slx");

    % Постоянное воздействие
    subplot(3,1,1);
    plot(out.y_task5_const.Time, out.y_task5_const.Data, 'LineWidth', 3, ...
        'DisplayName', sprintf('k_и=%.0f, k_п=%.0f', k_i, k_p));
    xlabel('Время, с');
    ylabel('y(t)', 'Interpreter', 'latex');

    % Линейное воздействие
    subplot(3,1,2);
    plot(out.y_task5_linear.Time, out.y_task5_linear.Data, 'LineWidth', 3, ...
        'DisplayName', sprintf('k_и=%.0f, k_п=%.0f', k_i, k_p));
    xlabel('Время, с');
    ylabel('y(t)', 'Interpreter', 'latex');

    % Гармоническое воздействие
    subplot(3,1,3);
    plot(out.y_task5_sin.Time, out.y_task5_sin.Data, 'LineWidth', 3, ...
        'DisplayName', sprintf('k_и=%.0f, k_п=%.0f', k_i, k_p));
    xlabel('Время, с');
    ylabel('y(t)', 'Interpreter', 'latex');
end

% Добавляем эталонные линии
subplot(3,1,1);
yline(A, 'k--', 'LineWidth', 3, 'DisplayName', target_const_label);
legend('show', 'Location', 'best');

subplot(3,1,2);
time = out.y_task5_linear.Time;
plot(time, v.*time, 'k--', 'LineWidth', 3, 'DisplayName', target_linear_label);
legend('show', 'Location', 'best');

subplot(3,1,3);
time = out.y_task5_sin.Time;
plot(time, A.*sin(omega.*time), 'k--', 'LineWidth', 3, 'DisplayName', target_sin_label);
legend('show', 'Location', 'best');


%% ================== Ошибки регулирования ==================
% Вычисление ошибок и построение в тех же форматах
time_max = 10;
% --- П-регулятор ---
fig = figure(6);
set(fig, 'Position',[0 0 width height]);
sgtitle('Ошибка регулирования: П-регулятор');

subplot(2,1,1); hold on; title('Постоянное воздействие'); grid on;
subplot(2,1,2); hold on; title('Линейное воздействие'); grid on;

for i = 1:3
    k = k_array(i);
    out = sim("lab4.slx");
    subplot(2,1,1);
    e = A - out.y_task3_const.Data;
    plot(out.y_task3_const.Time, e, 'LineWidth',2, ...
         'DisplayName', sprintf('k=%.0f', k_array(i)));
    xlabel('Время, с');
    ylabel('е(t)', 'Interpreter','latex');
    subplot(2,1,2);
    time = out.y_task3_linear.Time;
    e = v.*time - out.y_task3_linear.Data;
    plot(time, e, 'LineWidth',2, ...
         'DisplayName', sprintf('k=%.0f', k_array(i)));
    xlabel('Время, с');
    ylabel('е(t)', 'Interpreter','latex');
end
subplot(2,1,1); legend('show','Location','best');
subplot(2,1,2); legend('show','Location','best');

time_max = 50;

% --- И-регулятор ---
fig = figure(7);
set(fig, 'Position',[0 0 width height]);
sgtitle('Ошибка регулирования: И-регулятор');

subplot(3,1,1); hold on; title('Постоянное воздействие'); grid on;
subplot(3,1,2); hold on; title('Линейное воздействие'); grid on;
subplot(3,1,3); hold on; title('Квадратичное воздействие'); grid on;

for i = 1:3
    k = k_array(i);
    out = sim("lab4.slx");

    subplot(3,1,1);
    e = A - out.y_task4_const.Data;
    plot(out.y_task4_const.Time, e, 'LineWidth',2, ...
         'DisplayName', sprintf('k=%.1f', k));
    xlabel('Время, с');
    ylabel('е(t)', 'Interpreter','latex');
    subplot(3,1,2);
    time = out.y_task4_linear.Time;
    e = v.*time - out.y_task4_linear.Data;
    plot(time, e, 'LineWidth',2, ...
         'DisplayName', sprintf('k=%.1f', k));
    xlabel('Время, с');
    ylabel('е(t)', 'Interpreter','latex');
    subplot(3,1,3);
    time = out.y_task4_parabolic.Time;
    e = a.*time.^2 - out.y_task4_parabolic.Data;
    plot(time, e, 'LineWidth',2, ...
         'DisplayName', sprintf('k=%.1f', k));
    xlabel('Время, с');
    ylabel('е(t)', 'Interpreter','latex');
end
subplot(3,1,1); legend('show','Location','best');
subplot(3,1,2); legend('show','Location','best');
subplot(3,1,3); legend('show','Location','best');


% --- ПИ-регулятор ---
fig = figure(8);
set(fig, 'Position', [0 0 width height]);
sgtitle('Ошибка регулирования: ПИ-регулятор');

subplot(3,1,1); hold on; title('Постоянное воздействие'); grid on;
subplot(3,1,2); hold on; title('Линейное воздействие'); grid on;
subplot(3,1,3); hold on; title('Гармоническое воздействие'); grid on;

for i = 1:4
    k_p = k_p_array(i);
    k_i = k_i_array(i);
    out = sim("lab4.slx");

    % Постоянное воздействие
    subplot(3,1,1);
    e = A - out.y_task5_const.Data;
    plot(out.y_task5_const.Time, e, 'LineWidth', 3, ...
        'DisplayName', sprintf('k_и=%.0f, k_п=%.0f', k_i, k_p));
    xlabel('Время, с');
    ylabel('e(t)', 'Interpreter', 'latex');

    % Линейное воздействие
    subplot(3,1,2);
    time = out.y_task5_linear.Time;
    e = v.*time - out.y_task5_linear.Data;
    plot(time, e, 'LineWidth', 3, ...
        'DisplayName', sprintf('k_и=%.0f, k_п=%.0f', k_i, k_p));
    xlabel('Время, с');
    ylabel('e(t)', 'Interpreter', 'latex');

    % Гармоническое воздействие
    subplot(3,1,3);
    time = out.y_task5_sin.Time;
    e = A.*sin(omega.*time) - out.y_task5_sin.Data;
    plot(time, e, 'LineWidth', 3, ...
        'DisplayName', sprintf('k_и=%.0f, k_п=%.0f', k_i, k_p));
    xlabel('Время, с');
    ylabel('e(t)', 'Interpreter', 'latex');
end

subplot(3,1,1); legend('show', 'Location', 'best');
subplot(3,1,2); legend('show', 'Location', 'best');
subplot(3,1,3); legend('show', 'Location', 'best');


fig = figure(9);
set(fig, 'Position',[0 0 width height]);
hold on;
plot(out.y_task6.Time, out.y_task6.Data, 'LineWidth',3);
plot(time, 1 + sin(omega .* time), 'LineWidth',3, 'LineStyle','--');
grid on;
xlabel('Время, с');
ylabel('y(t)', 'Interpreter','latex');
legend('Выход системы с регулятором', '$$\sin(0.4t)$$', 'Interpreter', 'latex');

fig = figure(10);
set(fig, 'Position',[0 0 width height]);
hold on;
plot1 = plot(out.y_task6.Time, (sin(omega .* time) - out.y_task6.Data), 'LineWidth',3, 'DisplayName','Ошибка')
%plot(time, sin(omega .* time), 'LineWidth',3, 'LineStyle','--');
grid on;
xlabel('Время, с');
ylabel('e(t)', 'Interpreter','latex');

fig = figure(12);
set(fig, 'Position',[0 0 width height]);
hold on;
plot1 = plot(out.y_task6.Time, (1 + sin(omega .* time) - out.y_task6_2.Data), 'LineWidth',3, 'DisplayName','Ошибка');
plot3 = yline(0.348*1.05, 'LineWidth',3, 'LineStyle','--', 'DisplayName','Интервал 5%');
plot2 = plot([23.1], [0.37], '-s','MarkerSize',10,...
    'MarkerEdgeColor','red',...
    'MarkerFaceColor',[1 .6 .6], 'DisplayName','Момент попадания в интервал');
%plot(time, sin(omega .* time), 'LineWidth',3, 'LineStyle','--');
grid on;
xlabel('Время, с');
ylabel('e(t)', 'Interpreter','latex');
yline(0.348*0.95, 'LineWidth',3, 'LineStyle','--');
legend([plot1, plot2, plot3], 'Interpreter','latex');