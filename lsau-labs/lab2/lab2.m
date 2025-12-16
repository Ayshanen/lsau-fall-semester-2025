close all;
width  = 750; % Width of figure
height = 500; % Height of figure (by default in pixels)


lambda_1 = -2;
lambda_2 = -1.5;
lambda_3 = -0.8+0.6j;
lambda_4 = -0.8-0.6j;
lambda_5 = 6j;
lambda_6 = -6j;
lambda_7 = 0.8+6j;
lambda_8 = 0.8-6j;
lambda_9 = 2;
lambda_10 = 1.5;
lambda_11 = -0.4;
lambda_12 = 0.4;

lambdas = [lambda_1, lambda_2, lambda_3, lambda_4, lambda_5, lambda_6,lambda_7,lambda_8, lambda_9, lambda_10, lambda_11, lambda_12];

y_0 = [1, 1, 1, 0.05, 0.05, 0];
velocity_0 = [0, 0, 0, 0, 0, 0.1];

time = linspace(0, 10, 1000);


T1 = -1/lambda_1;
T2 = -1/lambda_2;
k = 2 * (T1+T2)/(T1*T2);

fig = figure(1);
for i = 1:6
    subplot(3, 2, i);
    hold on;
    title({sprintf('Система №%d', i)});

    lambda_1 = lambdas(2 * i - 1);
    lambda_2 = lambdas(2 * i);
    y_01 = (velocity_0(i) - lambda_2 * y_0(i)) / (lambda_1 - lambda_2);
    y_02 = y_0(i) - y_01;
    y_dot_0 = velocity_0(i);
    y_0_i = y_0(i);
    y = y_01 * exp(lambda_1 * time) + y_02 * exp(lambda_2 * time);
    a1 = -(lambda_1 + lambda_2);
    a0 = lambda_1 * lambda_2;
    out = sim("lab2_lsau.slx");
    set(fig, 'Position',[500 500 width height]);
    
    plot(time, y, 'LineWidth',3);
    xlabel('Время, с');
    ylabel('y(t)');
    
    
    plot(out.y_sim.Time, out.y_sim.Data, 'LineWidth',3, 'LineStyle','--');

    xlabel('Время, с');
    ylabel('y(t)');
    if (i == 1 || i == 2)
        legend('Аналитические расчёты', 'Моделирование', 'Location','northeast');
    end
    if (i == 3 || i == 4 || i == 5 || i == 6)
        legend('Аналитические расчёты', 'Моделирование', 'Location','northwest');
    end
    if i == 3
        ylim([-2, 2]);
    end
    grid on;
    disp([a0 a1]);
    

end
filename = 'task1_y.png';
saveas(figure(1), filename,'png');

fig = figure(2);
plot(out.simout.Time, out.simout.Data, 'LineWidth',3);
hold on;
%plot(out.simout1.Time, out.simout1.Data, 'LineWidth',3, 'LineStyle','--');
set(fig, 'Position',[500 500 width height]);
grid on;
%legend('Передаточные функции', 'Моделирование', 'Location','northwest');
%ylim([0, 2]);
xlabel('Время, с');
ylabel('y(t)');
filename = 'task2_y.png';
saveas(figure(2), filename,'png');




fig = figure(3);
var = linspace(-T2, 3 * T2, 1001);
func = (T1+var)./(T1*var);
plot1 = plot(var, func, 'LineWidth',3, 'LineStyle','--', 'Color', '#0000ff');
hold on;
xlabel('T1');
ylabel('k');
grid on;


%plot2 = xline(-T2, 'LineWidth', 3, 'LineStyle','--', 'Color', '#ffa500');

set(fig, 'Position',[500 500 width height]);
grid on;
mask = (var >0); 
var_fill = var(mask);
func_fill = func(mask);
plot3 = yline(0, 'LineWidth',3, 'LineStyle','--', 'Color', [0 0 0]);
plot2 = xline(0, 'LineWidth',3, 'LineStyle','--', 'Color', [1 0 0]);


legend([plot1, plot2, plot3], {'$k=\frac{T_1+T_2}{T_1T_2}$', '$T_1=0$', '$k=0$'}, 'Interpreter', 'latex', 'FontSize', 12);
area(var_fill, func_fill, 'FaceAlpha', 0.5, 'FaceColor', 'green', 'DisplayName', 'Область устойчивости');
xlim([-0.5, 1.5]);
ylim([-(T1+T2)/(T1*T2), 2 * (T1+T2)/(T1*T2)]);
filename = 'task2_area1.png';
saveas(figure(3), filename,'png');




fig = figure(4);
var = linspace(-T1, 3 * T1, 1001);
func = (T2+var)./(T2*var);
plot1 = plot(var, func, 'LineWidth',3, 'LineStyle','--', 'Color', '#0000ff');
hold on;
xlabel('T2');
ylabel('k');
grid on;


%plot2 = xline(-T1, 'LineWidth', 3, 'LineStyle','--', 'Color', '#ffa500');

set(fig, 'Position',[500 500 width height]);
grid on;
mask = (var >0); 
var_fill = var(mask);
func_fill = func(mask);
plot3 = yline(0, 'LineWidth',3, 'LineStyle','--', 'Color', [0 0 0]);
plot2 = xline(0, 'LineWidth',3, 'LineStyle','--', 'Color', [1 0 0]);


legend([plot1, plot2, plot3], {'$k=\frac{T_1+T_2}{T_1T_2}$', '$T_2=0$', '$k=0$'}, 'Interpreter', 'latex', 'FontSize', 12);
area(var_fill, func_fill, 'FaceAlpha', 0.5, 'FaceColor', 'green', 'DisplayName', 'Область устойчивости');
xlim([-0.5, 1.5]);
ylim([-(T1+T2)/(T1*T2), 2 * (T1+T2)/(T1*T2)]);
filename = 'task2_area2.png';
saveas(figure(4), filename,'png');


fig = figure(5);
t = out.simout.Time;              
g_an = cos(8*t) - exp(8*t).*sin(2*t);


plot(out.simout2.Time, out.simout2.Data, 'LineWidth',3);
hold on;

plot(t, g_an, 'LineWidth',3, 'LineStyle','--');


set(fig, 'Position',[500 500 width height]);
xlabel('Время, с');
ylabel('g(t)');
grid on;


legend('Моделирование', 'Желаемый выход');
filename = 'task3_g.png';
saveas(figure(5), filename,'png');

fig = figure(6);

hold on;
%plot(time, y, 'LineWidth',3, 'LineStyle','--');
plot(out.simout2.Time, g_an-out.simout2.Data, 'LineWidth',3);

set(fig, 'Position',[500 500 width height]);
xlabel('Время, с');
ylabel('Ошибка');
grid on;
filename = 'task3_error.png';
saveas(figure(6), filename,'png');


figure(10);
plot(out.simout4.Time, out.simout4.Data);
