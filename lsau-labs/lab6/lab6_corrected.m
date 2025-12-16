close all;
s = tf('s');

set(0,'DefaultFigurePosition',[200 200 1400/1.5 700/1.5]);

%% ================= ПАРАМЕТРЫ =================
t_final = 10;
nyquist_freqs = logspace(-3,5,2000);
bode_w = logspace(-2,4,5000);

%% ================= СИСТЕМЫ =================
a_1 = 1; a_2 = 2; a_3 = -3;
W1 = (10*(s+5)*(s+6)*(s-7)*(s-8))/((s-a_1)*(s-a_2)*(s-a_3)*((s-2)^2+25));

b_1 = -1+2j; b_2 = -1-2j; b_3 = -3; b_4 = -4; b_5 = -2;
W2 = (10*(s+8)*(s+6)*(s-7)*(s-8))/((s-b_1)*(s-b_2)*(s-b_3)*(s-b_4)*(s-b_5));

W3 = (100*(s+3)*(s+4)*(s+5)*(s+6))/((s-1-2j)*(s-1+2j)*(s-2)*(s-3)*(s+1));

systems = {W1,W2,W3};
names = {'W_1(s)','W_2(s)','W_3(s)'};
k = [1 1 1];

%% ================= ОСНОВНОЙ ЦИКЛ =================
for i = 1:length(systems)

    W = systems{i};
    name = names{i};
    Wc = feedback(k(i)*W,1);

    %% -------- Полюса --------
    figure;
    subplot(1,2,1); hold on; grid on; axis equal;
    plot(real(pole(W)),imag(pole(W)),'rx','MarkerSize',12,'LineWidth',2);
    plot(real(pole(Wc)),imag(pole(Wc)),'bo','MarkerSize',8,'LineWidth',2);
    xline(0,'k--','LineWidth',1.5);

    xlabel('\Re(s)','Interpreter','tex','FontSize',14);
    ylabel('tex\Im(s)tex','Interpreter','tex','FontSize',14);
    title(['Полюса системы ',name],'Interpreter','tex','FontSize',18);
    legend({'Разомкнутая','Замкнутая'},'Interpreter','tex','Location','best');

    subplot(1,2,2); hold on; grid on; axis equal;
    z = zero(W);
    if ~isempty(z)
        plot(real(z),imag(z),'gs','MarkerSize',10,'LineWidth',2);
    end
    xlabel('tex\Re(s)','Interpreter','tex');
    ylabel('\Im(s)','Interpreter','tex');
    title(['Нули системы ',name],'Interpreter','tex','FontSize',18);

    %% -------- Nyquist (КАК БЫЛ) --------
    figure; hold on; grid on;
    title(['Годограф Найквиста ',name],'Interpreter','tex','FontSize',18);
    xlabel('\Re\,W(j\omega)','Interpreter','tex');
    ylabel('\Im\,W(j\omega)','Interpreter','tex');

    prev = findobj(gca,'Type','line');
    nyquist(W,nyquist_freqs);
    allL = findobj(gca,'Type','line');
    newL = setdiff(allL,prev);

    col = get(newL(1),'Color');
    for h = reshape(newL,1,[])
        set(h,'LineWidth',3,'Color',col);
    end

    h1 = plot(-1,0,'rx','MarkerSize',12,'LineWidth',2);
    hleg = plot(nan,nan,'-','Color',col,'LineWidth',3);

    legend([hleg h1],{['Годограф Найквиста ',name],'(-1,0)'}, ...
           'Interpreter','tex','Location','best');

    %% -------- Bode --------
    [mag,ph,w] = bode(W,bode_w);
    mag = squeeze(mag); ph = squeeze(ph);

    figure;
    subplot(2,1,1);
    semilogx(w,20*log10(mag),'LineWidth',3); grid on;
    ylabel('Амплитуда, дБ','Interpreter','tex');
    title(['Частотные характеристики ',name],'Interpreter','tex','FontSize',18);

    subplot(2,1,2);
    semilogx(w,ph,'LineWidth',3); grid on;
    xlabel('\omega','Interpreter','tex');
    ylabel('Фаза, ^\circ','Interpreter','tex');

    %% -------- STEP (ТОЛЬКО ЗАМКНУТАЯ) --------
    figure;
    [y,t] = step(Wc,t_final);
    plot(t,y,'LineWidth',3); grid on;
    xlabel('t, c','Interpreter','tex');
    ylabel('y(t)','Interpreter','tex');
    title(['Переходная характеристика ',name], ...
          'Interpreter','tex','FontSize',18);

end

%% ================= W1, W2 при разных k =================
W_1 = (s-3)/(s^2+9*s+3);
W_2 = (10*s^2-2*s+0.1)/(10*s^3-20*s^2+8*s);
sys_list = {W_1,W_2};
sys_names = {'W_1','W_2'};
k_values = [1 3 5 10];

for si = 1:2
    figure;
    for kk = 1:length(k_values)
        subplot(2,2,kk); hold on; grid on;
        Wc = feedback(k_values(kk)*sys_list{si},1);
        [y,t] = step(Wc,t_final);
        plot(t,y,'LineWidth',3);
        xlabel('t, c','Interpreter','tex');
        ylabel('y(t)','Interpreter','tex');
        title(sprintf('k = %g',k_values(kk)), ...
              'Interpreter','tex','FontSize',16);
    end
    sgtitle(['Переходные характеристики ',sys_names{si}], ...
            'Interpreter','tex','FontSize',18);
end

%% ================= W3, W4 с запаздыванием =================
W3 = (5*s+10)/(s^2+4);
W4 = (8*s^2+4*s-12)/(10*s^2-10*s+18);

taus = [0 0.1 0.4 0.5];
systems = {W3,W4};
names = {'W_3(s)','W_4(s)'};

for idx = 1:2
    figure;
    for i = 1:length(taus)
        subplot(2,2,i); hold on; grid on;
        Wc = feedback(systems{idx}*exp(-taus(i)*s),1);
        [y,t] = step(Wc,10);
        plot(t,y,'LineWidth',3);
        xlabel('t, c','Interpreter','tex');
        ylabel('y(t)','Interpreter','tex');
        title(['\tau = ',num2str(taus(i)),''], ...
              'Interpreter','tex','FontSize',16);
    end
    sgtitle(['Переходные характеристики ',names{idx}], ...
            'Interpreter','tex','FontSize',18);
end
