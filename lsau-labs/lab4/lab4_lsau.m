close all;
width  = 500 * 2; % Width of figure
height = 500 * 2; % Height of figure (by default in pixels)


time_max = 20;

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
%plot(out.y_reg2.Time, out.y_reg2.Data, 'LineWidth',3);
grid on;
xlabel('Время, с');
ylabel('y(t)', 'Interpreter','latex');
title('Схема с ПД регулятором');


k_array = [0.25, 0.75, 1];
k_i_array = [1, 2, 3];
k_p_array = [1, 2,3 ];

for i = 1:3
    k = k_array(i);
    k_i = k_i_array(i);
    k_p = k_p_array(i);
    out = sim("lab4.slx");

    fig = figure(3);
    set(fig, 'Position',[0 0 width height]);
    subplot(2, 1, 1);
    hold on;
    plot(out.y_task3_const.Time, out.y_task3_const.Data, 'LineWidth',3);
    grid on;
   
    subplot(2, 1, 2);
    hold on;
    plot(out.y_task3_linear.Time, out.y_task3_linear.Data, 'LineWidth',3);
    
    grid on;
    

    fig = figure(4);
    set(fig, 'Position',[0 0 width height]);
    hold on;
    subplot(3, 1, 1);
    plot(out.y_task4_const.Time, out.y_task4_const.Data, 'LineWidth',3);
    yline(A, 'LineWidth',3, 'LineStyle','--');
    grid on;

    subplot(3, 1, 2);
    hold on;
    plot(out.y_task4_linear.Time, out.y_task4_linear.Data, 'LineWidth',3);
    plot(time, v .* time, 'LineWidth',3, 'LineStyle','--');
    grid on;

    subplot(3, 1, 3);
    hold on;
    plot(out.y_task4_parabolic.Time, out.y_task4_parabolic.Data, 'LineWidth',3);
    %plot(time, a .* time .* time, 'LineWidth',3, 'LineStyle','--');
    grid on;
    
    
    fig = figure(5);
    set(fig, 'Position',[0 0 width height]);
    hold on;
    subplot(3, 1, 1);
    plot(out.y_task5_const.Time, out.y_task5_const.Data, 'LineWidth',3);
    %yline(A, 'LineWidth',3, 'LineStyle','--');
    grid on;

    subplot(3, 1, 2);
    hold on;
    plot(out.y_task5_linear.Time, out.y_task5_linear.Data, 'LineWidth',3);
    %plot(time, v .* time, 'LineWidth',3, 'LineStyle','--');
    grid on;

    subplot(3, 1, 3);
    hold on;
    plot(out.y_task5_sin.Time, out.y_task5_sin.Data, 'LineWidth',3);
    %plot(time, sin(omega .* time), 'LineWidth',3, 'LineStyle','--');
    grid on;
end



for i = 1:3
    k = k_array(i);
    k_i = k_i_array(i);
    k_p = k_p_array(i);
    fig = figure(3);
    sgtitle('П-регулятор');
    subplot(2, 1, 1);
    yline(A, 'LineWidth',3, 'LineStyle','--');

    subplot(2, 1, 2);
    plot(time, v .* time, 'LineWidth',3, 'LineStyle','--');
    

    fig = figure(4);
    sgtitle('И-регулятор');
    subplot(3, 1, 1);
    yline(A, 'LineWidth',3, 'LineStyle','--');
    subplot(3, 1, 2);
    plot(time, v .* time, 'LineWidth',3, 'LineStyle','--');
    subplot(3, 1, 3);
    plot(time, a .* time .* time, 'LineWidth',3, 'LineStyle','--');
    legend();
    
    fig = figure(5);
    sgtitle('ПИ-регулятор');
    subplot(3, 1, 1);
    yline(A, 'LineWidth',3, 'LineStyle','--');
    subplot(3, 1, 2);
    plot(time, v .* time, 'LineWidth',3, 'LineStyle','--');
    subplot(3, 1, 3);
    plot(time, sin(omega .* time), 'LineWidth',3, 'LineStyle','--');
end


for i = 1:3
    
    k = k_array(i);
    k_i = k_i_array(i);
    k_p = k_p_array(i);
    out = sim("lab4.slx");

    time = out.y_task3_linear.Time;

    fig = figure(6);
    set(fig, 'Position',[0 0 width height]);
    subplot(2, 1, 1);
    hold on;
    plot(time, out.y_task3_const.Data - A * ones(length(time)), 'LineWidth',3);
    grid on;
   
    subplot(2, 1, 2);
    hold on;
    plot(time, out.y_task3_linear.Data - v .* time, 'LineWidth',3);
    %plot(time, v .* time, 'LineWidth',3, 'LineStyle','--');
    grid on;
    

    fig = figure(7);
    set(fig, 'Position',[0 0 width height]);
    hold on;
    subplot(3, 1, 1);
    plot(time, out.y_task4_const.Data - A, 'LineWidth',3);
    %yline(1, 'LineWidth',3, 'LineStyle','--');
    grid on;

    subplot(3, 1, 2);
    hold on;
    plot(time, out.y_task4_linear.Data - v .* time, 'LineWidth',3);
    %plot(time, v .* time, 'LineWidth',3, 'LineStyle','--');
    grid on;

    subplot(3, 1, 3);
    hold on;
    plot(time, out.y_task4_parabolic.Data - a .* time .* time, 'LineWidth',3);
    %plot(time, a .* time .* time, 'LineWidth',3, 'LineStyle','--');
    grid on;
    
    
    fig = figure(8);
    set(fig, 'Position',[0 0 width height]);
    hold on;
    subplot(3, 1, 1);
    plot(time, out.y_task5_const.Data - A, 'LineWidth',3);
    %yline(A, 'LineWidth',3, 'LineStyle','--');
    grid on;

    subplot(3, 1, 2);
    hold on;
    plot(time, out.y_task5_linear.Data - v .* time, 'LineWidth',3);
    %plot(time, v .* time, 'LineWidth',3, 'LineStyle','--');
    grid on;

    subplot(3, 1, 3);
    hold on;
    plot(time, out.y_task5_sin.Data - sin(omega .* time), 'LineWidth',3);
    %plot(time, sin(omega .* time), 'LineWidth',3, 'LineStyle','--');
    grid on;
end

fig = figure(6);
sgtitle('Ошибка П-регулятора');

fig = figure(7);
sgtitle('Ошибка И-регулятора');

fig = figure(8);
sgtitle('Ошибка ПИ-регулятора');


fig = figure(9);
set(fig, 'Position',[0 0 width height]);
hold on;
plot(out.y_task6.Time, out.y_task6.Data, 'LineWidth',3);
plot(time, sin(omega .* time), 'LineWidth',3, 'LineStyle','--');
grid on;
xlabel('Время, с');
ylabel('y(t)', 'Interpreter','latex');
