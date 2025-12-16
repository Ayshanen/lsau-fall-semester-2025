a2 = 10;
a1 = 31;
a0 = 30;
b2 = 21;
b1 = 12;
b0 = 15;

lambda_1 = -2;
lambda_2 = -3;
lambda_3 = -5;

c1 = 25;
c2 = -84;
c3 = 80;

x      = 0;   % Screen position
y      = 0;   % Screen position
width  = 600; % Width of figure
height = 400; % Height of figure (by default in pixels)

out = sim("lab1_lsau.slx");

fig = figure(1);

set(fig, 'Position',[0 0 500 1500]);
subplot(2, 1, 1);
plot(out.u_task1.Time, out.u_task1.Data, 'LineWidth',3);
xlabel('Время, с');
ylabel('u(t)');
grid on;

subplot(2, 1, 2);
plot(out.y_task1.Time, out.y_task1.Data, 'LineWidth',3);
xlabel('Время, с');
ylabel('y(t)');
hold on;

grid on;
xlim([-0.5 5]);

saveas(figure(1), 'task1_uy.png','png');

fig = figure(2);
subplot(2, 1, 2);
set(fig, 'Position',[0 0 500 1500]);
plot(out.y21.Time, out.y21.Data, 'LineWidth',4);
xlabel('Время, с');
ylabel('y(t)');
hold on;
plot(out.y22.Time, out.y22.Data, 'LineWidth',4,'LineStyle','--');
plot(out.y23.Time, out.y23.Data, 'LineWidth',4,'LineStyle',':');
plot(out.y23.Time, out.y23.Data, 'x');
grid on;
legend('Каноническая управляемая форма', 'Каноническая наблюдаемая форма', 'Каноническая диагональная форма', 'Передаточная функция');
xlim([-0.5 5]);
subplot(2, 1, 1);
plot(out.u_task1.Time, out.u_task1.Data, 'LineWidth',3);
xlabel('Время, с');
ylabel('u(t)');
grid on;

saveas(figure(2), 'task2_uy.png','png');

fig = figure(3);
set(fig, 'Position',[0 0 500 1500]);
subplot(2, 1, 2);
plot(out.y1_task3.Time, out.y1_task3.Data, 'LineWidth',3);
ylim([-0.5 1]);
xlabel('Время, с');
ylabel('y(t)');
hold on;
plot(out.y2_task3.Time, out.y2_task3.Data, 'LineWidth',3);
grid on;
legend('y1(t)', 'y2(t)');

subplot(2, 1, 1);
plot(out.u1_task3.Time, out.u1_task3.Data, 'LineWidth',3);
ylim([-1.5 1.5]);
xlabel('Время, с');
ylabel('u(t)');
hold on;
plot(out.u2_task3.Time, out.u2_task3.Data, 'LineWidth',3);
grid on;
legend('u1(t)', 'u2(t)');

saveas(figure(3), 'task3_uy.png','png');


fig = figure(4);
set(fig, 'Position',[0 0 500 1500]);
subplot(2, 1, 2);
plot(out.y1_task4.Time, out.y1_task4.Data, 'LineWidth',3);
xlabel('Время, с');
ylabel('y(t)');
hold on;
plot(out.y2_task4.Time, out.y2_task4.Data, 'LineWidth',3);
grid on;
legend('y1(t)', 'y2(t)');

subplot(2, 1, 1);
plot(out.u1_task4.Time, out.u1_task4.Data, 'LineWidth',3);
ylim([-1.5 1.5]);
xlabel('Время, с');
ylabel('u(t)');
hold on;
plot(out.u2_task4.Time, out.u2_task4.Data, 'LineWidth',3);
grid on;
legend({'u1(t)', 'u2(t)'});

saveas(figure(4), 'task4_uy.png','png');

