%%%%%%%%%%%%%%%%%%%%%%%%%%%

%   SEASONNAL VARIATIONS OF DVV      %

%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Objectives : 
% 1-this code is used to map the seasonal strength distribution (seasonal
% effects) of a given area. 2-And finally delete seasonal variations from dvv
% measurements.

CC=0;
AC=1;
BOTH =0;

do_plot=0;

%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                                                                                         QUALITY CRITERIAS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    % add matrix dvv + corr coeff %
    addpath('/home/delouche/Documents/PHD/pycorr_dev-master/codes_laurent/2015_2020_luke/2010-2022/');
    H=pycorr.dvv_('pydb_dvv__01_03s__stack_60__stack_shift_5__tf_40.h5'); %% 40S PERFECT ONE
    
  
         %  I- delete extreme values (according to stretching vector)
         % We have to change these values for different period band, for
         % [5-10]s averything is highr or lower than these values.... 
         H.dvv.dvv(H.dvv.dvv<=-4.88e-3)=nan;
         H.dvv.dvv(H.dvv.dvv>=4.88e-3)=nan;
       
    
        % II- choose best dvv in fct of corrcoeff 
            %Mean corrcoef per path and then apply threshold 
             in.cc_min=0.75                ;
             in.cc_max=0.98                 ;
             
         
            MAT=zeros(1,size(H.dvv.dvv,2));
            for i=1:length(H.dvv.corrcoef)
                lol = nanmean(H.dvv.corrcoef(:,i));
                MAT(i)=lol;
            end

            I_cc=find(MAT >= in.cc_min & MAT < in.cc_max);
            data_qc=H.dvv.dvv(1:length(H.dvv.date2),I_cc);
            id=H.dvv.id(:,I_cc);
            lat=H.dvv.lat(:,I_cc);
            lon=H.dvv.lon(:,I_cc);
            dist=H.dvv.dist(:,I_cc);
            corr_coef=H.dvv.corrcoef(:,I_cc);
  %          coeffmatrix=H.dvv.coeffmatrix(:,:,I_cc);
        
        % III- Missing data too important = delete column  TF : 1=delete 0=keep
        %[R,TF] = rmmissing(A) removes missing entries from an array or table, also returns a logical vector corresponding to the rows or columns of A that were removed.
            [prunedData,TF] = rmmissing(data_qc,2,'MinNumMissing',round(size(H.dvv.dvv,1)*70/100)); %  correspond to delete every station who don't have 80% of data

            TF1=~TF; % invert 1 and 0 to choose id station, lat, lon etc choose 80% data
            TF1=logical(TF1);
            id=id(:,TF1);
            lat=lat(:,TF1);
            lon=lon(:,TF1);
            dist=dist(:,TF1);
            corr_coef=corr_coef(:,TF1);
  %          coeffmatrix=coeffmatrix(:,:,TF1);
            

%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                                                                                         CHOOSE AC, CC OR BOTH
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
           
            
            % I- Find Index ACs
            pp=[];
            for i =1:size(prunedData,2)
                a=id(1,i);
                b=id(2,i);
                c=ismember(a,b);
                pp=[pp c];
            end
         
            pp=logical(pp); % allow us to select ACs after
            
            
%             % II- Linear interpolation missing data
%             % initialization
%             lin_dvv=zeros(size(prunedData,1),size(prunedData,2));
%             
%             for k=1:size(prunedData,2)
%             lin_dvv(:,k)=inpaint_nans(prunedData(:,k),4);% 4=linear interp
%             end
             
            
            
            % III- choose AC, CC or both
        
            if CC ==1
                 pp1=~pp; % FOR CROSS-CORR ONLY
                 dvv=prunedData(:,pp1);
%                  dvv=lin_dvv(:,pp1);
            end
            
            if AC ==1
                pp1=pp; % FOR AC
                dvv=prunedData(:,pp1);
%                 dvv=lin_dvv(:,pp1);      
                AC_id=id(:,pp1);
                LAT=lat(:,pp1);
                LON=lon(:,pp1);

            end
            
            if BOTH ==1
                dvv=prunedData;
%                 dvv=lin_dvv;
            end
                

            
            
          
            
            
            
            
%%
 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                                                                                        1-  COMPUTATION CORRCOEFF ON DVVS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    formatIn = 'dd-mmm-yyyy HH:MM:SS';


% SELECT DATES
% Date 1
%DateString = '01-Mar-2015 23:59:59';% for 2015-20XX
DateString = '28-Feb-2015 23:59:59';
for_date1=datenum(DateString,formatIn);
fdate1=find(H.dvv.date2==for_date1);
    
% Date 2
DateString = '28-Feb-2016 23:59:59'; %29
for_date2=datenum(DateString,formatIn);
fdate2=find(H.dvv.date2==for_date2);

% Date 3
DateString ='27-Feb-2017 23:59:59';%28
for_date3=datenum(DateString,formatIn);
fdate3=find(H.dvv.date2==for_date3);

% Date 4
DateString ='27-Feb-2018 23:59:59';%28
for_date4=datenum(DateString,formatIn);
fdate4=find(H.dvv.date2==for_date4);

% Date 5
DateString ='27-Feb-2019 23:59:59';%28
for_date5=datenum(DateString,formatIn);
fdate5=find(H.dvv.date2==for_date5);

% Date 6
DateString ='27-Feb-2020 23:59:59';%28
for_date6=datenum(DateString,formatIn);
fdate6=find(H.dvv.date2==for_date6);

   vd = [fdate1,fdate2,fdate3,fdate4,fdate5,fdate6]

% Initialization
matrix_cc=[];
MAMA=[];
result=[];
VECTOR_RESULT =table;

% Computation correlation coefficient between differents years of dvvs
for k =1:size(dvv,2)
    
    for ii =1:length(vd)-1
        
    %define the first vector
    v1 = dvv(vd(ii):vd(ii+1),k);
      I1 = find(isnan(v1)==0);
      
      
          for  i3= 1:length(vd)-1
            
              v2 = dvv(vd(i3):vd(i3+1),k);
                I2 = find(isnan(v2)==0);
      
               M1=ismember(I1,I2);

               New_I=I1(M1);
               
                        % compute xcc
                        xcc = corrcoef((v1(New_I)),(v2(New_I)));

                         %   disp(length(B(I1)))
%                        hold on, plot(A(I1));
%                        hold on, plot(B(I1));
                        try
                        result(ii,i3) = xcc(2,1);
                        catch ME
                            result(ii,i3)=nan;
                        end

          end
    end
    
            % remove values of AC
         result_mod=result;
         result_mod(result_mod>0.999)=nan;
         
         med= median(result_mod,'all','omitnan'); % median of xcc !!

         result_mod(result_mod<med)=nan;
             
        % determine if seasonal var exist or not 
          cc_result = nanmean(result_mod,'all');
 
%         Lat=LAT(k);
%         Lon=LON(k);

          
          VECTOR_RESULT.Var1(k)={AC_id(1,k)};
%           VECTOR_RESULT.Var2(k)=Lat;
%           VECTOR_RESULT.Var3(k)=Lon;

%           VECTOR_RESULT.Var2(k)=Name_sta.Lat_deg_(kk);
%           VECTOR_RESULT.Var3(k)=Name_sta.Long_deg_(kk);
          VECTOR_RESULT.Var4(k)=cc_result;
          VECTOR_RESULT.Var5(k)=med;
          VECTOR_RESULT.Var7{k}=array2table(result);
          VECTOR_RESULT.Var8{k}=array2table(result_mod);
    
    
    
    
end

                
    
              
     
     



% Matrix with good index
if AC ==1 || CC==1
    final_m.dvv.dvv= dvv; 
    final_m.id=id(:,pp1);
    final_m.lat=lat(:,pp1);
    final_m.lon=lon(:,pp1);
    final_m.dist=dist(:,pp1);
    final_m.cc_diff_y=VECTOR_RESULT.Var4;
    %final_m.cc_diff_y=matrix_cc;
    final_m.dvv.date1=H.dvv.date1;
    final_m.dvv.date2=H.dvv.date2;
    final_m.dvv.date=H.dvv.date;
    final_m.dvv.in=H.dvv.in;
    final_m.dvv.in_ml=H.dvv.in_ml;
    final_m.dvv.md_c=H.dvv.md_c;
    final_m.corr_coef=corr_coef(:,pp1);
%    final_m.coeffmatrix=coeffmatrix(:,:,pp1);
elseif BOTH ==1
    final_m.dvv.dvv= dvv; 
    final_m.id=id;
    final_m.lat=lat;
    final_m.lon=lon;
    final_m.dist=dist;
    final_m.cc_diff_y=matrix_cc;
    final_m.dvv.date1=H.dvv.date1;
    final_m.dvv.date2=H.dvv.date2;
    final_m.dvv.date=H.dvv.date;
    final_m.dvv.in=H.dvv.in;
    final_m.dvv.in_ml=H.dvv.in_ml;
    final_m.dvv.md_c=H.dvv.md_c;
    final_m.dvv.corr_coef=corr_coef;
 %   final_m.dvv.coeffmatrix=coeffmatrix;
end




%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                                                                                         MEAN RESULT AROUND STATION 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   

% Find station
            na1=unique(final_m.id(1,:));
            na2=unique(final_m.id(2,:));
            LON=[];LAT=[];
            for k=1:length(na1)
            try
            Index = find(contains(final_m.id(1,:),na1(k)));
            lat=final_m.lat(1,Index(1));
            lon=final_m.lon(1,Index(1));
            LAT=[LAT lat];
            LON=[LON lon];
            catch ME
            end
            end
            LON2=[];LAT2=[];
            for k=1:length(na2)
            try
            Index2 = find(contains(final_m.id(2,:),na2(k)));
            lat=final_m.lat(2,Index2(1));
            lon=final_m.lon(2,Index2(1));
            LAT2=[LAT2 lat];
            LON2=[LON2 lon];
            catch ME
            end
            end
            Lon_tot=[LON LON2];
            Lat_tot=[LAT LAT2];
            name_tot=[na1 na2];

sta_list = table(name_tot', Lon_tot', Lat_tot', 'VariableNames', {'name_sta', 'Lon', 'Lat'});
B = unique(sta_list,'rows');



radius=0.1;
result=select_fct_radius(radius,B, final_m);
result(isnan(result))=0;

    
[h M]=find(result~=0);


%% 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                                                                                         2- COMPUTE XCORR BETWEEN DVVs AND TEMPERATURE  
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   
      
%     % I- Climatic station : for compute cross-corr with dvvs
%           path_cli='/home/delouche/Documents/PHD/climato_Greece/';
%          filename =  [path_cli 'patra.csv'] ;
%          CLI=readtable(filename); %% For T° = Var2 ; Rain = Var9;
%     
%     % II- Find shared values to compute xcorr  
%         DateString = datestr(H.dvv.date2);
%         formatIn = 'dd-mmm-yyyy';
%         GGGGG=datenum(DateString,formatIn);
%         AAAA=datenum(CLI.Var1(60:2190));
%         [sharedvals,idx] = ismember(AAAA,GGGGG);
%         temp=str2double(CLI.Var2(60:2190));%-nanmean(str2double(CLI.Var2)); % already made in SineFit
%         temp=temp(sharedvals);
%         temp(isnan(temp))=nanmean(temp);
%         
%         [sharedvals2,idx] = ismember(GGGGG,AAAA);
%         dvv(isnan(dvv))=0; %% PEUT ETRE FAIRE INTERP LINEAIRE ICI
%         dvv=dvv(sharedvals2,:);
% 
%         
% 
%     % Initialization
%     RESULT_XCC=zeros(size(dvv,2),1);
%     
%     % III- Computation
%     for k=1:size(dvv,2)
% 
%         XCC=corrcoef(temp,dvv(:,k));
%         RESULT_XCC(k)=XCC(1,2);
% 
%     end


%% 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                                                                                       3  - PLOTS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
 
if do_plot==1

    % I- Download location

    addpath('/home/delouche/Documents/PHD/Map_grd/');
    %addpath('/home/delouche/Documents/PHD/Code_Romeo/');

    % [x,y,z]=grdread2('gulf_corinth_unmasked.grd');
     [x,y,z]=grdread2('new_greece.grd');
      z(z<-100)=-100;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

     % 1- PLOT  RESULT  XCORR
 
            h=figure('Visible','on')
            ax1=axes;

            set(gcf, 'Position',  [400, -250, 1600, 1200])
            imagesc(x,y,z);axis xy
           cmapsea=[1 1 1; 1 1 1]; cmapland=[180/255 180/255 180/255;133/255 133/255 133/255;87/255 87/255 87/255;50/255 50/255 50/255; 35/255 35/255 35/255; 21/255 21/255 21/255; 18/255 18/255 18/255; 15/255 15/255 15/255; 6/255 6/255 6/255];
           

%             cmapsea=[24/255 24/255 24/255; 61/255 61/255 61/255]; cmapland=[133/255 133/255 133/255;87/255 87/255 87/255; 35/255 35/255 35/255];
         %   cmapsea  = [.1  0.1 .1;  0.1 0.1 .1];
         %  cmapland = [.3 0.3 0.3;0.5 0.5 0.5; 0.7 0.7 0.7];
            ii=demcmap(z,400,cmapsea,cmapland);
            colormap(ax1,ii)
            colorbar(ax1,'Position',...
            [0.831314878892731 0.121660241606357 0.0177335640138322 0.116540757838396],...
            'Color',[1 1 1]);

            % FOR LINES XCORR DVVs / T°
            hc=line_with_color(final_m.lon,final_m.lat,RESULT_XCC,[0 0.7]);
            hold on, plot(B.Lon(M),B.Lat(M),'MarkerFaceColor',[0 0 0],'MarkerSize',7,'Marker','^','LineStyle','none','Color',[1 1 1])

            xlim([min(x) max(x)]);
            ylim([min(y) max(y)]);
 
 
 
     % 2- FOR  RESULT  CORRCOEFF  DVVs
     
        % Make oceans white
        z(z>0)=1;
        z(z<0)=0;
        z(isnan(z))=0;

        [Xi, Yi] = meshgrid(linspace(min(x),max(x),size(z,2)),linspace(min(y),max(y),size(z,1)));
        %interp_cc = griddata(final_m.lon(1,:),final_m.lat(1,:), final_m.cc, Xi, Yi,'natural');%% for AC
        interp_cc = griddata(B.Lon,B.Lat, result, Xi, Yi,'natural');%% for cc = result and not final_m.cc


        for j=1:size(z,1)
            for k=1:size(z,2)
                if z(j,k)==0
                interp_cc(j,k)=nan;
                else
                continue
                end
            end
        end

        Data_Array =interp_cc;
        imAlpha=ones(size(Data_Array));
        imAlpha(isnan(Data_Array))=1e-9; % WHITE FOR OCEAN
        figure,imagesc(x,y,Data_Array,'AlphaData',imAlpha);
        set(gca,'color',1*[1 1 1]);
        axis xy
        hc=triangles_with_color(final_m.lon,final_m.lat,matrix_cc,[0 1]);

        hold on, plot(B.Lon(M),B.Lat(M),'MarkerFaceColor',[0 0 0],'MarkerSize',5,'Marker','^','LineStyle','none','Color',[1 1 1])
end

%% 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                                                                                       4- CORRCOEF DVVs AND TEMPERATURE SHIFTED + RMS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
 
    % I- Climatic station : for compute corrcoef with dvv
         path_cli='/home/delouche/Documents/PHD/meteo_Greece/';
         filename =  [path_cli 'patra.csv'] ;
         CLI=readtable(filename); %% For T° = Var2 ; Rain = Var9;
    
    % II- Find shared values to compute cc  
        DateString = datestr(H.dvv.date2);
        formatIn = 'dd-mmm-yyyy';
        GGGGG=datenum(DateString,formatIn);
        AAAA=datenum(CLI.Var1);
        [sharedvals,idx] = ismember(AAAA,GGGGG);
        
        temp=str2double(CLI.Var2);%-nanmean(str2double(CLI.Var2)); % already made in SineFit
        temp=temp(sharedvals);
        
                
        % If nan in temperature data, replace it by (previous+next) /2
                isn = isnan(temp); %// determine which values are NaN
                inum = find(~isn); %// indices of numbers
                inan = find(isn); %// indices of NaNs
                comp = bsxfun(@lt,inan.',inum); %'// for each (number,NaN): 1 if NaN precedes num
                [~, upper] = max(comp); %// next number to each NaN (max finds *first* maximum)
                temp(isn) = (temp(inum(upper))+temp(inum(upper-1)))/2; %// fill with average



        
        [sharedvals2,idx] = ismember(GGGGG,AAAA);
        %dvv(isnan(dvv))=0; %% PEUT ETRE FAIRE INTERP LINEAIRE ICI
        dvv_for_temp=dvv(sharedvals2,:);


    % I- Good amplitude temperature and fitting curve
        temp=temp*0.0001;
        Fs=1/(5*86400);
        T=1/Fs;
        L=length(temp);
        t = (0:L-1)*T;
                
        SineParams=sineFit(t,temp');
        
        xx=t;
        %xx=H.dvv.date2(1):(H.dvv.date2(end)-H.dvv.date2(1))/426:H.dvv.date2(end); % vector 427 pts
        %test=temp'-(SineParams(1)+SineParams(2)*sin(2*pi*SineParams(3)*xx+SineParams(4)));
    
        fit_temp= SineParams(1)+SineParams(2)*sin(2*pi*SineParams(3)*xx+SineParams(4));
        fit_temp=fit_temp-nanmean(fit_temp);
        
    % II- Define delay for temperature 
        delay=[0:1:60]; 
        delays_days=[0:5:300];
%         delay=[0,1,2,4,6,12,18,24,30,36,42]; % corresponding delays in days=[5,10,20,30,60,90,120]d;
%         delays_days=[0,5,10,20,30,60,90,120,150,180,210];


    % III- Computation corrcoef between temperature shifted and dvvs

    %Initialization
        mm=zeros(length(delay),size(dvv_for_temp,2));
        I_temp=find(isnan(temp)==0);
        
    for k=1:length(delay)
        Y = circshift(fit_temp,delay(k));
        Y=Y';
        for j=1:size(dvv_for_temp,2)
            I_dvv_temp=find(isnan(dvv_for_temp(:,j))==0);
            
            M_temp=ismember(I_temp,I_dvv_temp);
            
            I_temp_v2=I_temp(M_temp);
            
            toto= corrcoef(dvv_for_temp(I_temp_v2,j),Y(I_temp_v2));
            mm(k,j)=toto(1,2);
            
        end
    end
%     
%     
%     % IV- Computation RMS for each case
%     
%     %Initialization
% %     mat=[];
% %     mat_f=zeros(length(delay),size(dvv,2));
% %     dvv(dvv==0)=nan;  
% %     N=(size(dvv,1));
% %     
% %     %Computation RMS
% %     
% %     for d=1:length(delay) % loop on temperature delay
% %             Y = circshift(fit_temp,delay(k));
% %             Y=Y';
% %             
% %         for p=1:size(dvv,2) % loop on station
% %             mat=[];
% %             for i=1:size(dvv,1) % loop on time
% %               
% %                 formula=(1/N)*((dvv(i,p)-Y(i)).^2);
% %                 mat=[mat formula];     
% %                 
% %             end
% %             
% %             mat_f(d,p)=sqrt(nanmean(mat));
% %     
% %         end
% %     end
%         
    
%% 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                                                                                       5- CORRECTION TEMPERATURE 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
 
    % if corrcoef between temperature and dvvs <0.4 --> No correction
    % if corrcoef between temperature and dvvs>0.4 --> Correction of
    % temperature
    % corr_temp
    % The correlation coefficient is choosen following the matrix corrcoef(temp_shifted-dvvs)
    
%     corr_temp=0.;
%     new_dvv=zeros(size(dvv,1),size(dvv,2));
%     Max_delay_sta=zeros(1,size(dvv,2));
%     
%     %sav_mat=[];
%     sav_lon=[];
%     sav_lat=[];
%     sav_id=[];
%     
%     for i = 1:size(dvv,2)
%         
%             index_max = find(mm(:,i)==max(mm(:,i)));
%             Max_delay_sta(i)=delays_days(index_max);
%             if mm(index_max,i) > corr_temp
%                         Y = circshift(fit_temp,delay(index_max));
%                         Y=Y';
%                         Max_delay_sta(i)=delays_days(index_max);
%                         %sav_mat=[sav_mat dvv(:,i)];
%                         sav_lon=[sav_lon final_m.lon(:,i)];
%                         sav_lat=[sav_lat final_m.lat(:,i)];
%                         sav_id=[sav_id final_m.id(:,i)];
%                         
%                 new_dvv(:,i) = dvv(:,i)-Y;
%                 
%             else 
%                 new_dvv(:,i)=dvv(:,i);
%                 Max_delay_sta(i)=nan;
%                 continue
%             end
%     end
% 
%     
% if do_plot==1    
%     
%          % 1- PLOT  RESULT  ~ CC
%              [x,y,z]=grdread2('new_greece.grd');
%          %  [x,y,z]=grdread2('gulf_corinth_unmasked.grd');
% 
% 
%             h1=figure('Visible','on')
%             ax1=axes;
% 
%             set(gcf, 'Position',  [400, -250, 1600, 1200])
%             imagesc(x,y,z);axis xy
%             cmapsea  = [.1  0.1 .1;  0.1 0.1 .1];
%             cmapland = [.3 0.3 0.3;0.5 0.5 0.5; 0.7 0.7 0.7];
%             ii=demcmap(z,400,cmapsea,cmapland);
%             colormap(ax1,ii)
%             colorbar(ax1,'Position',...
%             [0.831314878892731 0.121660241606357 0.0177335640138322 0.116540757838396],...
%             'Color',[1 1 1]);
%  
% %             xlim([21.4 23])
% %             ylim([38 38.6])
%             hold on 
%             hc=line_with_color(final_m.lon,final_m.lat,Max_delay_sta,[0 300]);
% 
%             hold on, plot(B.Lon(M),B.Lat(M),'MarkerFaceColor',[0 0 0],'MarkerSize',7,'Marker','^','LineStyle','none','Color',[1 1 1])
%              
% %             xlim([21.4 23])
% %             ylim([38 38.6])
%             xlim([min(x) max(x)]);
%             ylim([min(y) max(y)]);
%         
%             % FOR triangles delay ~ AC
%             tc=triangles_with_color(final_m.lon,final_m.lat,Max_delay_sta,[0 300]);
% %           
%             xlim([min(x) max(x)]);
%              ylim([min(y) max(y)]);
%      
% %             xlim([21.4 23])
% %             ylim([38 38.6])
%     
%     
% end    
%     


%% 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                                                                                                       5- CORRECTION PORE PRESSURE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% 1st part : find good dvv + climato station close

 Id=  find(result>0.6);
 target = [final_m.lon(1,Id); final_m.lat(1,Id)] ;

for j =18%:length(Id)
             [climato_close, Distance_target ,all_sta_close,new_F] = find_climato(target(:,j))
disp(j)
%% 2nd part : compute dvv_syn from climato close

            path_cli='/home/delouche/Documents/PHD/meteo_Greece/';

                     filename =  [path_cli climato_close] ;
                    
                 
                     CLI=readtable(filename); %% For T° = Var2 ; Rain = Var9;

            tau = 0:1/180:1-1/180;%1:180; % days
         %  tau=1:180;
         %  tau = linspace(1/286.1,180/286.1,180);
            ti  = 1;
            tf  = 10;
            
            
         try
             
             
        %    time  = linspace(ti,tf,length(CLI.Var1)); % vector time
         %   time  = linspace(0,10,length(CLI.Var1)); % vector time

            time=linspace(1,length(CLI.Var1),length(CLI.Var1)) ; % 

            % parameters
            p1=str2double(CLI.Var9);
            %p1=p1-nanmean(p1);
            p1(isnan(p1))=0;

            dvv_test=dvv(:,Id(j)); %
            dvv_test(isnan(dvv_test))=0;
            
            N=(size(dvv_test,1));


            % ISMEMBER FOR DATE
             DateString = datestr(H.dvv.date2);
           % DateString = datestr(H.dvv.date2(1:size(dvv_test),1));

            formatIn = 'yyyy-mm-dd';
            
            GGGGG=datestr(DateString,formatIn);
            
            GGGGG=datenum(GGGGG);
            AAAA=datenum(CLI.Var1);
                    [sharedvals,idx] = ismember(GGGGG,AAAA);
                    [sharedvals2,idx2] = ismember(AAAA,GGGGG);

            dvv_test=dvv_test(sharedvals);
            %dvv_test=dvv_test(1:427);
            %p1=p1(sharedvals2);   



                    mat_r_conv=[];
                    mat_syn=[];
                    mat_si=[];


                    for k=1:180
                        y_exp  = exp(-tau(k)*time);
                        h=conv(y_exp,p1); % p1 =rain;
                        h=h(sharedvals2);

                        h=h-(nanmean(h));
                        a=cov(dvv_test,h)/(var(h,'omitnan'));
                        a1=a(2,1);
                        b=nanmean(dvv_test);
                        dvv_syn=b+a1.*(h);
                        dvv_b=a1.*(h);
                        dvv_a=h;
                        si= (1/N)*(sum((dvv_test-dvv_syn).^2));
                        mat_r_conv(k,:)=h;
                        mat_syn(k,:)=dvv_syn;
                        mat_si(k,:)=si;
                    end





% if do_plot ==1
%         figure, subplot(5,1,1), plot(GGGGG(sharedvals),dvv_test); subplot(5,1,2),bar((AAAA(sharedvals2)),p1(sharedvals2)),subplot(5,1,3),plot((AAAA(sharedvals2)),y_exp(sharedvals2)), subplot(5,1,1), plot(GGGGG(sharedvals),dvv_test); subplot(5,1,2),bar((AAAA(sharedvals2)),p1(sharedvals2)),subplot(5,1,3),plot((AAAA(sharedvals2)),y_exp(sharedvals2));subplot(5,1,4),plot((GGGGG(sharedvals)),h)
%         subplot(5,1,5),plot(GGGGG(sharedvals),dvv_syn)
% end



%if do_plot ==1

    
    [Imat_si, val_mat_si] =min(mat_si);
figure1 = figure('visible','on');
set(gcf, 'Position',  [200, -500, 2000, 1600])


        % Create axes
        axes1 = axes('Position',...
            [0.665178571428572 0.244757033248082 0.275974025974026 0.552429667519182]);
        hold(axes1,'on');
        % Create plot mat_si
        plot(tau,mat_si,'LineWidth',1.5,...
            'Color',[0.929411764705882 0.694117647058824 0.125490196078431]);
        box(axes1,'on');
        % Set the remaining axes properties
        set(axes1,'LineWidth',2,'XGrid','on','YGrid','on');

            title({ 'Min local :' val_mat_si, ', characteritic time :' 1/(tau(val_mat_si)), 'days'});


        
        
        % Create axes
        axes2 = axes('Position',...
            [0.105113636363636 0.520971867007672 0.51948051948052 0.276214833759591]);
        hold(axes2,'on');

        % Create multiple lines using matrix input to plot
        plot1 = plot(GGGGG(sharedvals),dvv_test,'LineWidth',1.5,'color','black');
        hold on, plot(GGGGG(sharedvals),mat_syn(val_mat_si,:),'LineWidth',1.5,'color',[0 0 1])
        xlim([GGGGG(1) GGGGG(end)])

        % Create title
        title({char(final_m.id(1,Id(j))), 'Meteolorogical station :' climato_close, 'Distance :' Distance_target});

        % Uncomment the following line to preserve the X-limits of the axes
        % xlim(axes2,[735965 738157]);
        box(axes2,'on');
        % Set the remaining axes properties
      %  set(axes2,'LineWidth',2,'XGrid','on','XTick',...
       %     [735965 736330 736696 737061 737426 737791 738157],'XTickLabel',...
          %  ['2015';'2016';'2017';'2018';'2019';'2020';'2021'],'YGrid','on');
        
                set(axes2,'LineWidth',2,'XGrid','on','YGrid','on');
        
        % Create axes
        axes3 = axes('Position',...
            [0.105113636363636 0.244757033248082 0.51948051948052 0.276214833759591]);
        hold(axes3,'on');

        % Create plot
        plot(AAAA,p1,'LineWidth',1.5,'Color',[0 0 1]);
        datetick('x')
        %xlim([GGGGG(1) GGGGG(end)])
        xlabel('days')
        
        
        box(axes3,'on');
        % Set the remaining axes properties
        set(axes3,'LineWidth',2,'XGrid','on','YGrid','on');


%end

    name_save=[char(final_m.id(1,Id(j)))];
    %processed_data_folder = '/home/delouche/Documents/PHD/pycorr_dev-master/codes_laurent/2015_2020_luke/pydb_dvv__01_03s__stack_60__stack_shift_5__tf_120/GOOD_RESULTS/pore_pressure/V2/';
    processed_data_folder = '/home/delouche/Documents/PHD/pycorr_dev-master/codes_laurent/2015_2020_luke/stretch_-5_5e-3/pore_pressure/30/';

    filename_v2 = strcat(name_save);
    full_path= char(strcat(processed_data_folder,filename_v2));
%     saveas(figure1,full_path,'png') 

    
                     catch ME
                     end


end


















    