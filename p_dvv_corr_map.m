%% Correlations and dvv %%

% Load dvv(pycorr.dvv_) & correlations(pycorr.live) & map for stations

%% FAIT ATTENTION ORDRE PATHS ENTRE DVV ET CORR

    %% 1- LOAD DVV 
    
    H=pycorr.dvv_('C1_m30_xcorr_daily_2015_2020__xcorr_norm/xcorr_all/pydb_dvv__01_03s__stack_60__stack_shift_5__tf_120.h5');
    p_dvv=H.dvv_p_mean()  % va faire apparaître une figure - osef

    
    
      %% 2-LOAD MAP 
    addpath('/home/delouche/Documents/PHD/Code_Romeo/Greece/maps/');
    addpath('/home/delouche/Documents/PHD/Code_Romeo/');

    [x,y,z]=grdread2('zoom_gulf_corinth_unmasked.grd');
    
    
for i=1: length(H.lon)
    %% 3-LOAD CORRELATIONS
    
    A=pycorr.live('C1_m30_xcorr_daily_2015_2020__xcorr_norm/xcorr_all');
    
    %FAIRE LOOP ICI SUR LE 1ER NBR = KPATHs
    [cc_mat ref]=A.read_cc_matrix(i,1,3); % (i,1,3) 1 et 3 = periode en s 
   
  

    
    %% 4- PLOT 
    
    % Create figure
figure1 = figure('visible','on');
set(gcf, 'Position',  [200, -500, 2000, 1600])


% Create axes - Correlations vs date
axes1 = axes('Parent',figure1,...
    'Position',[0.0995 0.582352941176471 0.57 0.199488491048593]);
    box(axes1,'on');
    % Set the remaining axes properties
    imagesc(mean([A.date1 A.date2]'),A.t,cc_mat);
    ylim([-50 50])
    caxis([-0.02 0.02])
    datetick('x')
    ylabel({'Correlation Time(s)'},'Units','pixels');
    %mycolormap= customcolormap(linspace(0,1,11), {'#a60026','#d83023','#f66e44','#faac5d','#ffdf93','#ffffbd','#def4f9','#abd9e9','#73add2','#4873b5','#313691'});
    colormap(axes1,'gray')
    colorbar(axes1,'Position',[0.0395 0.59769820971867 0.02 0.184143222506394]);
    set(axes1,'LineWidth',2,'XGrid','off','XGrid','on','XTick',...
    [735965 736330 736696 737061 737426 737791 738157],'XTickLabel',...
    {'','','','','','',''},'YGrid','off');
    
% Create axes - Stretching vs date
axes2 = axes('Parent',figure1,...
    'Position',[0.0995 0.376983813659694 0.57 0.205369127516777]);
    box(axes2,'on');
    % Set the remaining axes properties
    imagesc(H.dvv.date,H.dvv.in.stretch,H.dvv.coeffmatrix(:,:,i))                           % CHANGER  PAR i
    colormap(axes2,'jet')
colorbar(axes2,'Position',[0.0395 0.382864450127877 0.02 0.184143222506394]);
    ylabel({'\epsilon'});
      
    if H.lon(1,i) == H.lon(2,i)  %% CHANGER I
    caxis([0.7 1])
    else
        caxis([0.4 0.9])
    end
    datetick('x')
    
    set(axes2,'LineWidth',2,'XGrid','on','XTick',...
    [735965 736330 736696 737061 737426 737791 738157],'XTickLabel',...
    {'','','','','','',''},'YGrid','on','YTickLabel',{'','-1','0','1'});


% Create axes - dvv stations pairs
% Create axes
axes3 = axes('Parent',figure1,...
    'Position',[0.0995 0.168030690537084 0.57 0.214833759590793]);
hold(axes3,'on');
    box(axes3,'on');
    % Set the remaining axes properties
    plot(H.dvv.date2,H.dvv.dvv(:,i),'k','linewidth',2)                                    % CHANGER 1 PAR I
    datetick('x')
    ylabel({'\deltav/v'});
    set(axes3,'LineWidth',2,'XGrid','on','YGrid','on');

    
% Create axes - cc vs stretching
axes4 = axes('Parent',figure1,...
    'Position',[0.7295 0.490281329923274 0.24 0.29156010230179]);
    box(axes4,'on');
    % Set the remaining axes properties
    plot(H.dvv.in.stretch,H.dvv.coeffmatrix(:,:,i),'r');  % CHANGER 1 PAR i
    %xlim([-0.00201 0.00191]) % For fit perfectly... esthetique
    xlim([-0.0025 0.0025])
    ylabel({'Correlation Coefficient'});
    set(axes4,'LineWidth',2,'XGrid','on','YGrid','on');

% Create axes - map stations
axes5 = axes('Parent',figure1,...
    'Position',[0.7295 0.168030690537084 0.24 0.29156010230179]);
    box(axes5,'on');
    % Set the remaining axes properties
    imagesc(x,y,z);axis xy
%  xlim([min(x) max(x)]);
%  ylim([min(y) max(y)]);
    cmapsea  = [.1  0.1 .1;  0.1 0.1 .1];
    cmapland = [.3 0.3 0.3;0.5 0.5 0.5; 0.7 0.7 0.7];
    jj=demcmap(z,400,cmapsea,cmapland);
    colormap(axes5,jj)
    hold on
    plot(H.lon(:,:),H.lat(:,:),'MarkerFaceColor',[1 1 1],'MarkerSize',7.5,'Marker','^','LineStyle','none','Color',[1 1 1]); 
    plot(H.lon(:,i),H.lat(:,i),'MarkerFaceColor',[1 0 0],'MarkerSize',7.5,'Marker','^','LineStyle','none','Color',[1 1 1]); %% CHANGER PAR I
    set(axes5,'LineWidth',2,'XGrid','on','YGrid','on');

    
    
    %name =[char(H.id(:,i))];
        name=[char(H.id(1,i)) ,' - ', char(H.id(2,i)),' - ',num2str(H.dist(i)),'km'];

% Create textbox
annotation(figure1,'textbox',...
    [0.0995000000000002 0.810230179028133 0.364333333333333 0.0519181585677745],...
    'String',name,...
    'LineWidth',2,...
    'FontSize',14,...
    'FitBoxToText','off');


% Create textbox
annotation(figure1,'textbox',...
    [0.9595 0.459590792838875 0.0496666666666679 0.0460358056265985],...
    'String','x 10^{-3}',...
    'LineWidth',2,...
    'LineStyle','none',...
    'FitBoxToText','off');

% Create textbox
annotation(figure1,'textbox',...
    [0.8495 0.428900255754476 0.0599999999999999 0.0613810741687981],...
    'String','\epsilon',...
    'LineWidth',2,...
    'LineStyle','none',...
    'FitBoxToText','off');


% SAVE 

    name_save=[char(H.id(1,i)) ,' - ', char(H.id(2,i))];
    processed_data_folder = '/home/delouche/Documents/PHD/pycorr_dev-master/codes_laurent/C1_m30_xcorr_daily_2015_2020__xcorr_norm/DVV_CORR/';
    filename_v2 = strcat(name_save);
    full_path= char(strcat(processed_data_folder,filename_v2));
    saveas(figure1,full_path,'png') 



end