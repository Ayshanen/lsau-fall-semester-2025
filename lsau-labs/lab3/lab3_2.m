close all;
width  = 600 * 2; % Width of figure
height = 500 * 2; % Height of figure (by default in pixels)



num = [1]; 
den = [1];


lambda1 = [-1, -1, -1];                 
lambda2 = [-5, -1, -7];              
lambda3 = [-5, -7, -7];               
lambda4 = [-7, -7, -7];           
lambda5 = [-5, -7+5j, -7-5j];
lambda6 = [-5, -7+20j, -7-20j];
lambda7 = [-5, -1+5j, -1-5j];
lambda8 = [-5, -1+20j, -1-20j];

lambdas = {lambda1, lambda2, lambda3, lambda4, lambda5, lambda6, lambda7, lambda8};
denominator = {[], [], [], [], [], [], []};

set(groot, 'defaultTextInterpreter','latex');
set(groot, 'defaultAxesTickLabelInterpreter','latex');
set(groot, 'defaultLegendInterpreter','latex');

gap = 0.05;
y_dot = 0;
y_0 = 0;
t_stable_all = zeros(1,8);
fig = figure(1);    

time_max = 7;
time = linspace(0, time_max, 1000);

%tile = tiledlayout(2,2,'Padding','compact','TileSpacing','compact');


for i = 1:4
    subplot(2, 2, i);
    
    hold on;
    lambda_1 = lambdas{i}(1);
    lambda_2 = lambdas{i}(2);
    lambda_3 = lambdas{i}(3);

    poles = lambdas{i};
    
    denominator{i} = poly(poles);
    num = abs(prod(lambdas{i})); 
    den = denominator{i};
    out = sim("lab3_2_lsau.slx");
    %fig = figure(i);
    graph1 = plot(out.w.Time, out.w.Data, 'LineWidth',5);
    y = out.w.Data;
    t = out.w.Time;
    set(fig, 'Position',[0 0 width height]);
    grid on;
    graph2 = yline(1-gap, 'LineStyle','--', 'LineWidth', 4, 'Color', [0 0 0]);
    yline(1+gap, 'LineStyle','--', 'LineWidth', 4, 'Color', [0 0 0]);
    
    low = 1 - gap;
    high = 1 + gap;
    
    % Ищем первую точку, после которой сигнал не выходит за пределы диапазона
    idx = find(arrayfun(@(k) all(y(k:end) >= low & y(k:end) <= high), 1:length(y)), 1, 'first');
    
    if ~isempty(idx)
        t_stable = t(idx);
        % Рисуем вертикальную линию
        graph3 = xline(t_stable, '--r', 'LineWidth', 4);
    else
        t_stable = NaN;
    end

    y_stable = 1; % установившееся значение (если знаешь его заранее)
    [y_max, idx_max] = max(y); % максимум отклика
    t_max = t(idx_max);
    
    overshoot = abs(y_max - y_stable) / abs(y_stable);
    disp(i)
    legend([graph1, graph2, graph3], {'Выходной сигнал', 'Отклонение 5%', 'Момент попадания в интервал отклонения'}, 'Location', 'southeast', 'Interpreter','latex');
    
    % --- Отметим точку максимума на графике ---
    xlabel('Время, с');
    ylabel('Выходной сигнал y(t)', 'Interpreter','latex');
    title(sprintf('Система №%d', i));
    %disp(i + 't_stable = ' + t_stable);
    t_stable_all(i) = t_stable;
    fprintf('Система №%d:\n', i);
    %fprintf('  Степень устойчивости = %.4f\n', stability_degree);
    fprintf('  Время переходного процесса = %.2f\n', t_stable);
    
end
%set(findall(gcf,'-property','FontSize'),'FontSize',16);
%tile.TileSpacing = 'compact';  % расстояние между плитками
%tile.Padding = 'loose';

%tiles = tile.Children;  % все подграфики
%for k = 1:2  % верхний ряд
    %pos = tiles(k).Position;
    %pos(2) = pos(2) + 100;  % сдвигаем вниз
    %tiles(k).Position = pos;
%end



time_max = 5;
time = linspace(0, time_max, 1000);

overshoot_all = zeros(1,4);


fig = figure(2);
tile = tiledlayout(2,2,'Padding','compact','TileSpacing','compact');
for i = 5:8
    subplot(2, 2, i-4);
    %nexttile;
    lambda_1 = lambdas{i}(1);
    lambda_2 = lambdas{i}(2);
    lambda_3 = lambdas{i}(3);

    poles = lambdas{i};
    
    denominator{i} = poly(poles);
    num = abs(prod(lambdas{i})); 
    den = denominator{i};
    out = sim("lab3_2_lsau.slx");
    
    graph1 = plot(out.w.Time, out.w.Data, 'LineWidth',5);
    set(fig, 'Position',[0 0 width height]);
    grid on;
    graph2 = yline(1-gap, 'LineStyle','--', 'LineWidth', 4, 'Color', [0 0 0]);
    yline(1+gap, 'LineStyle','--', 'LineWidth', 4, 'Color', [0 0 0]);
        
    t = out.w.Time;
    y = squeeze(out.w.Data);   % "сжимаем" возможные лишние измерения
    t = t(:);
    y = y(:);
    
    low = 1 - gap;
    high = 1 + gap;
    
    % считаем NaN как "вне границы"
    outside = isnan(y) | (y < low) | (y > high);
    inside  = ~outside;
    
    % находим блоки, где inside == 1 (run-length)
    d = diff([0; inside; 0]);        % границы переходов 0->1 и 1->0
    runStarts = find(d == 1);       % индексы начала блоков inside
    runEnds   = find(d == -1) - 1;  % индексы конца блоков inside
    
    % ищем блок, который доходит до конца данных (runEnd == length(y))
    idxRunToEnd = find(runEnds == length(y), 1, 'first');
    
    % опция: минимальное время удержания внутри полосы (в секундах)
    % оставь =0 если не нужен, иначе поставь, например, 0.05 (50 ms) или 0.02*(t(end)-t(1))
    minHoldTime = 0;  
    
    if ~isempty(idxRunToEnd)
        startIdx = runStarts(idxRunToEnd);
        % проверяем минимальное время удержания (если включено)
        if minHoldTime > 0
            if (t(end) - t(startIdx)) >= minHoldTime
                t_stable = t(startIdx);
            else
                t_stable = NaN; % есть блок до конца, но он слишком короткий
            end
        else
            t_stable = t(startIdx);
        end
    else
        t_stable = NaN; % нет непрерывного блока до конца -> "не установилось" в рамках данных
    end
    
    % рисуем вертикальную линию стабилизации, если есть
    if ~isnan(t_stable)
        graph3 = xline(t_stable, '--r', 'LineWidth', 2);
        
    else
        % по желанию отметить, что стабилизации не найдено
        % text(t(end)*0.6, max(y), 'Not settled', 'Color', 'r');
    end
    
    % --- вычисление установившегося значения (среднее по последним точкам) ---
    nSS = max(3, round(0.05 * numel(y)));         % 5% последних точек или минимум 3
    y_ss = mean(y(end - nSS + 1 : end), 'omitnan');
    
    % --- находим максимум, но только в переходной части (до t_stable) ---
    if ~isnan(t_stable)
        idx_endTransient = find(t >= t_stable * 2, 1, 'first') - 1;
        if isempty(idx_endTransient)
            idx_endTransient = numel(y);
        end
    else
        idx_endTransient = numel(y); % если нет t_stable — берем весь сигнал
    end
    
    [ y_max, rel ] = max(y(1:idx_endTransient)); % максимум до устанавливаения (или по всему сигналу)
    idx_max = rel; % индекс в подотрезке 1:idx_endTransient
    t_max = t(idx_max);
    
    % --- перерегулирование ---
    if isempty(y_ss) || y_ss == 0
        overshoot = NaN;
    else
        overshoot = abs(y_max - y_ss) / abs(y_ss);
    end
    
    % --- пометим точку максимума и подпишем OS ---
    hold on;


    hold off;
    
    % --- оформить/подписи ---
    xlabel('Time (s)');
    ylabel('Output w(t)');
    title(sprintf('System %d — OS=%.2f%%', i, (overshoot*100)));
    grid on;
    xlabel('Время, с');
    ylabel('Выходной сигнал y(t)', 'Interpreter','latex');
    title(sprintf('Система №%d', i));
    %disp(i + 't_stable = ' + t_stable);
    %disp(i + 'overshoot = ' + overshoot*100);
    legend([graph1, graph2, graph3], {'Выходной сигнал', 'Отклонение 5%', 'Момент попадания в интервал отклонения'}, 'Location', 'southeast', 'Interpreter','latex');
    t_stable_all(i) = t_stable;
    overshoot_all(i) = overshoot;
    


    real_parts = real(poles);
    min_real = min(-real_parts);  % положительное значение для удобства
    stability_degree = min_real;  % степень устойчивости
    
    % --- Степень колебательности ---
    % Вычислим углы полюсов в комплексной плоскости
    angles = abs(imag(poles) ./ real(poles));  % в радианах

    % Нам нужен минимальный угол, который вместит все полюса
    % (т.е. максимальный из углов между осью Re<0 и вектором к полюсу)
    oscillatory_degree = max(angles);  % "ширина сектора", содержащего все полюса
    
    % Можно также в градусах:
    %oscillatory_degree_deg = rad2deg(oscillatory_degree);
    
    
    % --- Вывод в консоль ---
    fprintf('Система №%d:\n', i);
    fprintf('  Степень устойчивости = %.4f\n', stability_degree);
    fprintf('  Степень колебательности = %.2f\n', oscillatory_degree);
    fprintf('  Время переходного процесса = %.2f\n', t_stable);
    fprintf('  Перерегулирование в процентах = %.2f\n', overshoot * 100);
    fprintf('  Верхняя оценка колебательности = %.4f\n', exp(-pi/oscillatory_degree) * 100);
    
    %fprintf('  Класс устойчивости: %s\n\n', stability_class);
    %tiles = tile.Children;  % все подграфики

end
%
%disp(t_stable_all);
%disp(overshoot_all);
% Данные
lambda5 = [-5, -7+5j, -7-5j];
lambda6 = [-5, -7+20j, -7-20j];
lambda7 = [-5, -1+5j, -1-5j];
lambda8 = [-5, -1+20j, -1-20j];

% Список наборов и их метки
lambdas = {lambda5, lambda6, lambda7, lambda8};
labels = {'Система №5', 'Система №6', 'Система №7', 'Система №8'};

% Цвета
colors = lines(4);

figure;
hold on; grid on;
xlabel('Re($\lambda$)', 'Interpreter','latex', 'FontSize', 14);
ylabel('Im($\lambda$)', 'Interpreter','latex', 'FontSize', 14);
title('Расположение полюсов систем', 'FontSize', 16, 'Interpreter','latex');

% Построение наборов точек
for k = 1:length(lambdas)
    plot(real(lambdas{k}), imag(lambdas{k}), 'o', ...
        'Color', colors(k,:), ...
        'MarkerFaceColor', colors(k,:), ...
        'MarkerSize', 8, ...
        'DisplayName', labels{k});
end

% Общая точка
common_point = -5;
plot(real(common_point), imag(common_point), 'kp', ...
    'MarkerSize', 14, 'MarkerFaceColor', 'y', ...
    'DisplayName', 'Общая точка');

% Определяем все точки для масштабирования
all_points = [lambda5, lambda6, lambda7, lambda8];
x_min = min(real(all_points)) - 2;
x_max = max(real(all_points)) + 2;
y_min = min(imag(all_points)) - 5;
y_max = max(imag(all_points)) + 5;
xlim([x_min, x_max]);
ylim([y_min, y_max]);

% Масштаб: растянуть по горизонтали и сжать по вертикали
pbaspect([2 1 1]);  % соотношение сторон 2:1

% Легенда внутри графика
legend('Location', 'northeast', 'Interpreter','latex', 'FontSize', 12, 'Box', 'on');

% Улучшенный внешний вид
set(gca, 'FontSize', 12, 'LineWidth', 1);
