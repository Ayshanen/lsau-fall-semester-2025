close all;
width  = 500 * 2; % Width of figure
height = 500 * 2; % Height of figure (by default in pixels)

lambda_3 = -0.8+0.6j;
lambda_4 = -0.8-0.6j;
lambda_5 = 6j;
lambda_6 = -6j;
lambda_7 = 0.8+6j;
lambda_8 = 0.8-6j;


lambdas = [lambda_3, lambda_4, lambda_5, lambda_6, lambda_7, lambda_8];

time_max = 10;

time = linspace(0, time_max, 1000);

num = [1]; 
den = [1];

for i = 2:2
    fig = figure(i);
    set(fig, 'Position',[0 0 width height]);

    lambda_1 = lambdas(2 * i - 1);
    lambda_2 = lambdas(2 * i);

    a1 = -(lambda_1 + lambda_2);
    a0 = lambda_1 * lambda_2;
    disp([a0 a1]);
    out = sim("lab3_lsau.slx");
    
    subplot(3, 1, 1);
    hold on;
    plot(out.y_sim_1_1.Time, out.y_sim_1_1.Data, 'LineWidth',3);
    plot(out.y_sim_1_1.Time, out.y_sim0_1.Data, 'LineWidth',3);
    plot(out.y_sim_1_1.Time, out.y_sim1_1.Data, 'LineWidth',3);
    %ylim([-2, 10]);

    subplot(3, 1, 2);
    hold on;
    plot(out.y_sim_1_1.Time, out.y_sim_1_2.Data, 'LineWidth',3);
    plot(out.y_sim_1_1.Time, out.y_sim0_2.Data, 'LineWidth',3);
    plot(out.y_sim_1_1.Time, out.y_sim1_2.Data, 'LineWidth',3);
    %ylim([-2.8, 2.8]);

    subplot(3, 1, 3);
    hold on;
    plot(out.y_sim_1_1.Time, out.y_sim_1_3.Data, 'LineWidth',3);
    plot(out.y_sim_1_1.Time, out.y_sim0_3.Data, 'LineWidth',3);
    plot(out.y_sim_1_1.Time, out.y_sim1_3.Data, 'LineWidth',3);
    %ylim([-7, 4]);
    disp([a0 a1]);
end

labels = {'u(t) = 2.5', 'u(t)=0.6t', 'u(t)=\sin(4t)'};

for i = 1:1
    figure(i);
    for k = 1:3
        subplot(3, 1, k);
        xlabel('Время, с');
        ylabel('y(t)');
        grid on;
        title({sprintf(labels{k}, i)}, 'Interpreter', 'latex');
        legend({'$\dot{y}(0)=0, y(0)=-1$', '$\dot{y}(0)=0, y(0)=0$', '$\dot{y}(0)=0, y(0)=1$'}, 'Interpreter', 'latex', 'FontSize', 12, 'Location','best');
    end

    filename = 'task1_y_' + i;
    %saveas(figure(i), filename + 'png');
end

figure(1);
subplot(3, 1, 3);
title('u(t)=sin(4t)', 'Interpreter', 'latex');
