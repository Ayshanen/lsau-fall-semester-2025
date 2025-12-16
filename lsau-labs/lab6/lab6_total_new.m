close all;
s = tf('s');
set(0, 'DefaultFigurePosition', [200 200 1400  700 ]);
set(0, 'defaultTextInterpreter', 'tex');
set(0, 'defaultLegendInterpreter', 'tex');
set(0, 'defaultAxesTickLabelInterpreter', 'tex');
set(0, 'defaultAxesFontSize', 18); % Увеличенный шрифт для осей
set(0, 'defaultLegendFontSize', 18); % Увеличенный шрифт для легенды
set(0, 'defaultAxesLabelFontSizeMultiplier', 1.2); % Множитель для подписей осей
set(0, 'defaultAxesTitleFontSizeMultiplier', 1.3); % Множитель для заголовков
% Применение

% ========== Параметры ==========
t_final = 10;         % <- время моделирования для step по умолчанию (сек)
nyquist_freqs = logspace(-3, 5, 2000); % частоты для nyquist
bode_w = logspace(-2, 4, 5000);        % частоты для Bode

% === Примерные системы (ваши) ===
a_1 = 1;
a_2 = 2;
a_3 = -3;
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

k = [1, 1, 1];   % коэффициенты усиления для замкнутой системы (по умолчанию)

% ========================= Основной цикл по системам =========================
for i = 1:length(systems)
    W = systems{i};
    name = names{i};

    % Полюса/нули разомкнутой системы
    p_open = pole(W);
    z_open = zero(W);

    % Замкнутая система (по k(i))
    W_closed = feedback(k(i)*W, 1);
    p_closed = pole(W_closed);

    %% ---- Карта полюсов и нулей ----
    figure;
    subplot(2,1,1); hold on;
    plot(real(p_open), imag(p_open), 'rx', 'MarkerSize', 14, 'LineWidth', 4);
    plot(real(p_closed), imag(p_closed), 'bo', 'MarkerSize', 14, 'LineWidth', 4);
    xline(0,'k--','LineWidth',3);

    re_all = [real(p_open); real(p_closed)];
    im_all = [imag(p_open); imag(p_closed)];
    if isempty(re_all), re_all = [-1 1]; end
    if isempty(im_all), im_all = [-1 1]; end

    re_range = max(re_all)-min(re_all);
    im_range = max(im_all)-min(im_all);
    if re_range == 0, re_range = 1; end
    if im_range == 0, im_range = 1; end

    xlim([min(re_all)-0.1*re_range, max(re_all)+0.1*re_range]);
    ylim([min(im_all)-0.1*im_range, max(im_all)+0.1*im_range]);

    grid on; axis equal;
    xlabel('Re(s)'); ylabel('Im(s)');
    title(['Полюса системы ', name]);
    legend('Полюса разомкнутой','Полюса замкнутой','Location','best');

    subplot(2,1,2); hold on;
    if ~isempty(z_open)
        plot(real(z_open), imag(z_open), 'gs', 'MarkerSize', 14, 'LineWidth', 4);
        xlim([min(real(z_open))-1, max(real(z_open))+1]);
        ylim([min(imag(z_open))-1, max(imag(z_open))+1]);
    else
        xlim([-1 1]); ylim([-1 1]);
    end
    xlabel('Re(s)'); ylabel('Im(s)');
    grid on; axis equal;
    title(['Нули системы ', name]);
    %legend('Нули разомкнутой','Location','best');

    %% ---- Найквист ----
    figure; hold on; grid on;
    title(['Годограф Найквиста ', name]);
    xlabel('Re(W(j\omega))'); ylabel('Im(W(j\omega))');

    % Захват существующих линий до вызова nyquist, чтобы выделить новые
    prev_lines = findobj(gca,'Type','line');

    % Рисуем nyquist (встроенная функция сохранит направление стрелками)
    nyquist(W, nyquist_freqs);

    % Найдём только что добавленные линии (их обычно 2: положительная и зеркальная)
    all_lines = findobj(gca,'Type','line');
    new_lines = setdiff(all_lines, prev_lines);

    % Если что-то не найдено — используем все линии
    if isempty(new_lines)
        new_lines = all_lines;
    end

    % Привяжем единый цвет ко всем частям кривой и установим толщину
    % берём первый цвет из палитры (или текущего цвета линии)
    first_color = get(new_lines(1), 'Color');
    for hh = reshape(new_lines,1,[])
        try
            set(hh, 'LineWidth', 3, 'Color', first_color);
        catch
            % игнорируем невалидные объекты
        end
    end

    % Отметка точки (-1,0) красным крестом и добавление в легенду
    h_minus1 = plot(-1, 0, 'rx', 'MarkerSize', 12, 'LineWidth', 2);
    % Соберём подписи для легенды: сначала кривые Nyquist (одна подпись), потом точка (-1,0)
    % Чтобы легенда корректно отразила одну общую подпись для кривой (а не две одинаковые),
    % добавим невидимую линию с тем же цветом для подписи:
    h_for_legend = plot(nan, nan, '-', 'LineWidth', 3, 'Color', first_color); %#ok<NASGU>

    legend([h_for_legend, h_minus1], {['Годограф Найквиста ', name], '(-1, 0)'}, 'Location','best', 'Interpreter','tex');

    % ---- Приближение к окрестности (-1,0) если график "уходит на бесконечность" ----
    % Для оценки возьмём данные Nyquist: извлечём X и Y из линий (если возможно)
    % Собираем координаты из новых линий
    re_all_pts = [];
    im_all_pts = [];
    for hh = reshape(new_lines,1,[])
        xd = get(hh,'XData');
        yd = get(hh,'YData');
        if ~isempty(xd) && ~all(isnan(xd))
            re_all_pts = [re_all_pts, xd(:).']; %#ok<AGROW>
            im_all_pts = [im_all_pts, yd(:).']; %#ok<AGROW>
        end
    end

    if ~isempty(re_all_pts)
        % если есть точки с очень большой амплитудой — считаем, что кривая уходит на бесконечность
        if max(abs(re_all_pts))>1e2 || max(abs(im_all_pts))>1e2
            % найдём минимальное расстояние до (-1,0) по истинным (неразмерным) координатам
            dists = sqrt( (re_all_pts + 1).^2 + (im_all_pts).^2 );
            minD = min(dists);
            % зададим радиус обзора (span) исходя из minD — не слишком маленький и не слишком большой
            span = max(0.3, min(5, 5*minD));
            %xlim([-1-span, -1+span]);
            %ylim([-span, span]);
            % добавим сетку и подпись о приближении
            %text(-1+0.02*span, -span+0.08*span, 'zoom near (-1,0)', 'FontSize', 9, 'Color', 'k');
        end
    end

    %% ---- Bode (ЛАЧХ и ЛФЧХ) ----
    [mag, phase, wout] = bode(W, bode_w);
    mag = squeeze(mag);
    phase = squeeze(phase);

    figure;
    subplot(2,1,1);
    hmag = semilogx(wout, 20*log10(mag), 'LineWidth', 3, 'DisplayName', '\varphi(\omega)'); hold on; grid on;
    ylabel('Амплитуда, дБ');
    title(['Частотные характеристики ', name]);

    % Поиск пересечений 0 dB
    idx = find((20*log10(mag(1:end-1))>0) & (20*log10(mag(2:end))<0));
    w_cut = [];
    for jj = 1:length(idx)
        x1 = wout(idx(jj)); x2 = wout(idx(jj)+1);
        y1 = 20*log10(mag(idx(jj)));
        y2 = 20*log10(mag(idx(jj)+1));
        w_cross = x1 + (x2-x1)*(0 - y1)/(y2-y1);
        w_cut(end+1) = w_cross;
        xline(w_cross,'r--','LineWidth',3);
    end

    % Легенда для magnitude: показываем частоты среза (если есть)
    if isempty(w_cut)
        legend(hmag, {'|G(j\omega)| — нет пересечений 0 dB'}, 'Location','best', 'Interpreter','tex');
    else
        % формируем строки
        cuts_str = arrayfun(@(w)sprintf('\\omega_c = %.3g рад/с', w), w_cut, 'UniformOutput', false);
        legend_entries = [{'A(\omega)'}, cuts_str];
        legend(legend_entries, 'Location', 'best', 'Interpreter','tex');
    end

    subplot(2,1,2);
    hphase = semilogx(wout, phase, 'LineWidth', 3, 'DisplayName', '\varphi(\omega)'); hold on; grid on;
    ylabel('Фаза, °'); xlabel('\omega');

    for wc = w_cut
        xline(wc,'r--','LineWidth',3);
    end

    % Легенда для фазы — аналогично
    if isempty(w_cut)
        legend(hphase, {'\angle G(j\omega) — нет пересечений 0 dB'}, 'Location','best');
    else
        legend_entries_phase = [{'\phi(\omega)'}, cuts_str];
        legend(legend_entries_phase, 'Location','best');
    end

    %% ---- Переходные характеристики (step) ----
    % Здесь рисуем одну кривую для разомкнутой (open) и одну или несколько для замкнутой
    figure; hold on; 
    subplot(2, 1, 1);
    hold on;
    grid on;
    sgtitle(['Переходные характеристики ', name], 'FontSize', 24);
    xlabel('t, c'); ylabel('y(t)');
    title("Разомкнутая система");

    % Разомкнутая — один раз
    [y_open, t_open] = step(W, t_final);
    h_open = plot(t_open, y_open, 'b-', 'LineWidth', 3, 'DisplayName', 'Разомкнутая');
    y_lim = ylim;
    y_range = diff(y_lim);
    marg = 0.08 * y_range;
    ylim([y_lim(1) - marg, y_lim(2) + marg]);
    % Замкнутая — один раз (используем k(i))
    subplot(2, 1, 2);
    hold on;
    grid on;
    xlabel('t, c'); ylabel('y(t)');
    title("Замкнутая система");
    [y_closed, t_closed] = step(W_closed, t_final);
    h_closed = plot(t_closed, y_closed, 'LineWidth', 3, 'DisplayName', sprintf('Замкнутая'));
    y_lim = ylim;
    y_range = diff(y_lim);
    marg = 0.08 * y_range;
    ylim([y_lim(1) - marg, y_lim(2) + marg]);
    %legend('Location','best');
    hold off;

    %% ---- Вывод частот среза в консоль ----
    if isempty(w_cut)
        fprintf("\nДля %s: 0 dB не пересекается.\n", name);
    else
        fprintf("\nДля %s частоты среза (0 dB):\n", name);
        disp(w_cut.');
    end

    fprintf("-----------------------------------------\n");
end

% ========================================================================
% === Дополнительный блок: анализ W1 и W2 по разным k (обновлённый) ===
% ========================================================================
W_1 = (s - 3)/(s^2 + 9*s + 3);
W_2 = (10*s^2-2*s+0.1)/(10*s^3-20*s^2+8*s);

k_values = [0.7 1 3 5];
sys_list = {W_1, W_2};
sys_names = {'W_1','W_2'};
nyquist_freqs = logspace(-3,4,10000);  % частоты для Nyquist
t_final = 10;                          % время моделирования для step

for si = 1:2
    Wsys = sys_list{si};
    name = sys_names{si};

    %% --- Nyquist ---
    figure; hold on; grid on;
    title(['Годограф Найквиста ', name]);
    xlabel('Re'); ylabel('Im');

    cmap = lines(length(k_values));

    % отметка (-1,0)
    h_minus1 = plot(-1,0,'rx','MarkerSize',12,'LineWidth',3,'DisplayName','(-1,0)');

    for kk = 1:length(k_values)
        G = k_values(kk) * Wsys;

        % частотный отклик
        [re, im, ~] = nyquist(G, nyquist_freqs);
        re = squeeze(re); im = squeeze(im);

        col = cmap(kk,:);

        % --- положительная ветвь с легендой
        h_pos = plot(re, im, 'LineWidth',3, 'Color', col, 'DisplayName', sprintf('k = %g', k_values(kk)));
        % --- зеркальная ветвь без легенды
        plot(re, -im, 'LineWidth',3, 'Color', col, 'HandleVisibility','off');

        % --- стрелка направления движения ---
        arrow_idx = round(length(re)*0.5);  % середина кривой
        dx = re(arrow_idx+1) - re(arrow_idx);
        dy = im(arrow_idx+1) - im(arrow_idx);
        L = sqrt(dx^2 + dy^2);
        scale = 0.3 / L;  % нормируем длину стрелки
        quiver(re(arrow_idx), im(arrow_idx), dx*scale, dy*scale, 0, ...
               'Color', col, 'LineWidth',2, 'MaxHeadSize',1, 'AutoScale','off', 'HandleVisibility','off');
    end

    % приближение к окрестности (-1,0)
    axis([-4 2 -3 3]);
    legend('show','Location','best');
    hold off;


    %% --- Step: open один раз, closed для каждого k ---
    figure; hold on; grid on;
    sgtitle(['Переходные характеристики для ', name], 'FontSize', 24);
    xlabel('t, с'); ylabel('y(t)');

    % разомкнутая
    [y_open, t_open] = step(Wsys, 100);
    %plot(t_open, y_open, 'k-', 'LineWidth',3, 'DisplayName',[name ' разомкнутая']);

    % замкнутые
    for kk = 1:length(k_values)
        subplot(2, 2, kk);
        Wc = feedback(k_values(kk) * Wsys, 1);
        [ycl, tcl] = step(Wc, 50);
        plot(tcl, ycl, 'LineWidth',3, 'Color', cmap(kk,:));
        title(sprintf('k=%g', k_values(kk)));
        grid on;
        y_lim = ylim;
        y_range = diff(y_lim);
        marg = 0.08 * y_range;
        ylim([y_lim(1) - marg, y_lim(2) + marg]);
    end
    %legend('Location','best');
    hold off;

end




%% === Блок для W3 и W4 с τ-запаздыванием ===

W3 = (5*s+10)/(s^2+4);  
W4 = (8*s^2+4*s-12)/(10*s^2-10*s+18);

taus = [0, .1, .5, 1];        
systems = {W3, W4};
names   = {'W_3(s)', 'W_4(s)'};

for idx = 1:2
    W = systems{idx};

    fprintf("\n============================================\n");
    fprintf("   Анализ системы %s \n", names{idx});
    fprintf("============================================\n\n");

    %% --- Найквист для разных τ ---
    figure; hold on; grid on;
    title(['Годограф Найквиста ', names{idx}, ' при разных \tau']);
    xlabel('Re W(j\omega)'); ylabel('Im W(j\omega)');

    cmap = lines(length(taus));

    % отметка (-1,0)
    h_minus1 = plot(-1,0,'rx','MarkerSize',14,'LineWidth',3,'DisplayName','(-1,0)');

    for i = 1:length(taus)
        tau = taus(i);
        Wtau = W * exp(-tau * s);

        % частотный отклик
        [re, im, ~] = nyquist(Wtau, logspace(-3,4,6000));
        re = squeeze(re); im = squeeze(im);

        col = cmap(i,:);

        % --- рисуем ±ω
        h_curve = plot(re, im, 'LineWidth',3,'Color',col,'DisplayName',['\tau = ', num2str(tau)]);
        plot(re, -im, 'LineWidth',3,'Color',col,'HandleVisibility','off');

        % --- стрелка направления ---
        arrow_idx = round(length(re)*0.5);  % позиция стрелки
        dx = re(arrow_idx+1) - re(arrow_idx);
        dy = im(arrow_idx+1) - im(arrow_idx);
        L = sqrt(dx^2 + dy^2);            % длина сегмента
        scale = 0.3 / L;                  % нормируем длину стрелки
        quiver(re(arrow_idx), im(arrow_idx), dx*scale, dy*scale, ...
               0, 'Color', col, 'LineWidth',2, 'MaxHeadSize',1, 'AutoScale','off', 'HandleVisibility','off');

        % вывод запаса устойчивости по фазе
        %[~, Pm, ~, ~] = margin(Wtau);
        %fprintf("tau = %.2f → Запас устойчивости по фазе PM = %.2f°\n", tau, Pm);
    end

    legend('show','Location','best');
    %axis([-4 2 -3 3]);  % приближение к (-1,0)
    hold off;

    %% --- Step-response ---
    figure; hold on; grid on;
    sgtitle(['Переходные характеристики для ', names{idx}], 'FontSize', 24);
    xlabel('t, с'); ylabel('y(t)');

    for i = 1:length(taus)
        subplot(2, 2, i);
        hold on;
        tau = taus(i);
        Wtau = W * exp(-tau * s);
        Wtau = feedback(Wtau, 1);
        [y, t] = step(Wtau, 100); 
        title(['\tau =', num2str(tau)] );
        
        plot(t, y, 'LineWidth',3);
        y_lim = ylim;
        y_range = diff(y_lim);
        marg = 0.08 * y_range;
        ylim([y_lim(1) - marg, y_lim(2) + marg]);
        grid on;
        %legend('Interpreter','tex');
    end

    %legend show;
    hold off;
end
