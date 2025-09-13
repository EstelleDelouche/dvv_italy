      function x=SELECT_path(H,target,r,varargin)
        % select paths having the appropriate distance/cc_min                   ;
        in.cc_min=0.8  ;
        in.cc_max=0.99;  
        in.cmp =[1: numel(H.dvv.in_ml.cmp)] ; 
        in=lang.parse_options(in,varargin) ;
        
        
        
        
        %MISSING DATA TOO IMPORTANT = DELETE COLUMN -- TF : 1=delete 0=keep
    %%    [R,TF] = rmmissing(A) removes missing entries from an array or table, also returns a logical vector corresponding to the rows or columns of A that were removed.
        %[prunedData,TF] = rmmissing(H.dvv.dvv,2,'MinNumMissing',round(size(H.dvv.dvv,1)*20/100)); %  correspond to delete every station who doesn't have 80% of data
        prunedData=H.dvv.dvv;
        
%         TF1=~TF; % invert 1 and 0 to choose i.d station, lat, lon etc choose 80% data
%         TF1=logical(TF1);
        id=H.dvv.id;
        lat=H.dvv.lat;
        lon=H.dvv.lon;
        dist=H.dvv.dist;
        corrcoef=H.dvv.corrcoef;
  %      coeffmatrix=H.dvv.coeffmatrix;
        
        
  % Define the radius of the circle (distance from target to furthest accepted point
  %  r = 100; 


        [ndate, npath] =size(prunedData);
        ncmp = numel(in.cmp)          ;
        %I_dist=find(H.dist<=in.dist(2) & H.dist >= in.dist(1));
        % initialisation
        x.dvv=nan(ndate,npath,ncmp) ;
        x.dvv_mean=zeros(ndate,ncmp);
        x.dvv_med =zeros(ndate,ncmp);
        x.cc_mean =zeros(ndate,ncmp);
        x.nmeas   =zeros(ndate,ncmp);
        
        withinRange2 = zeros(2,size(lat,2));
        
        
       latVec = lat;
       lonVec= lon;

for k =1 : length(latVec)
% Compute the distance of each (lon,lat) coordinate from target
    % lonVec is a vector of longitudinal coordinates
    % latVec is a vector of latitudinal coordinates
    dist_1 = my_distance(target(2),target(1),latVec(1,k),lonVec(1,k)); 
    
% Detect which coordinates are within range
withinRange2(1,k) = dist_1 <= r;   % withinRange is a logical vector the same size as lonVec | latVec

%Second computation for the 2nd station in the couple
    dist_2 = my_distance(target(2),target(1),latVec(2,k),lonVec(2,k));

% Second detection 
withinRange2(2,k) = dist_2 <=r;

end

        
        

%      % Define the radius of the circle (distance from target to furthest accepted point
%      %  r = 100; 
% 
% 
%         [ndate, npath] =size(H.dvv.dvv);
%         ncmp = numel(in.cmp)          ;
%         %I_dist=find(H.dist<=in.dist(2) & H.dist >= in.dist(1) );
%         % initialisation
%         x.dvv=nan(ndate,npath,ncmp) ;
%         x.dvv_mean=zeros(ndate,ncmp);
%         x.dvv_med =zeros(ndate,ncmp);
%         x.cc_mean =zeros(ndate,ncmp);
%         x.nmeas   =zeros(ndate,ncmp);
%         
%         withinRange = zeros(size(H.lat));
%         
%         
%        latVec = H.lat;
%        lonVec= H.lon;
% 
% for k =1 : length(latVec)
% % Compute the distance of each (lon,lat) coordinate from target
%     % lonVec is a vector of longitudinal coordinates
%     % latVec is a vector of latitudinal coordinates
%     dist_1 = my_distance(target(2),target(1),latVec(1,k),lonVec(1,k)); 
%     
% % Detect which coordinates are within range
% withinRange(1,k) = dist_1 <= r;   % withinRange is a logical vector the same size as lonVec | latVec
% 
% %Second computation for the 2nd station in the couple
%     dist_2 = my_dista nce(target(2),target(1),latVec(2,k),lonVec(2,k));
% 
% % Second detection 
% withinRange(2,k) = dist_2 <=r;
% 
% end


% Find index in dvv matrix of stations inside the radius
I_dist = find(withinRange2(1,:) == 1 & withinRange2(2,:) == 1);
%I_dist=H.dvv.dvv(:,I);
        
             x.id=id(:,I_dist);
           %  x.coeffmatrix=coeffmatrix(:,:,I_dist);
             x.dvv=prunedData(:,I_dist);
             x.index_dvv =I_dist;
             x.lon=lon(:,I_dist);
             x.lat=lat(:,I_dist);
             x.dist=dist(:,I_dist);

             
        for icmp=1:ncmp 
          for idate=1:ndate
            I_cc=find(corrcoef(idate,:,icmp) >= in.cc_min & corrcoef(idate,:,icmp) < in.cc_max);
            
            I=intersect(I_dist,I_cc);disp(I)
            num_stack(idate)=numel(I);
            
            if ~isempty(I)
             x.dvv_mean(idate,icmp) = nanmean(prunedData(idate,I,icmp))   ;
             x.dvv_med(idate,icmp) = nanmedian(prunedData(idate,I,icmp))   ;
             x.cc_mean(idate,icmp) = nanmean(corrcoef(idate,I,icmp));
             x.nmeas(idate,icmp)   = numel(I)                          ;
             %x.dvv(idate,I,icmp)   = H.dvv.dvv(idate,I,icmp)           ;
            end
            
          end
          x.cmp_dvv  =nanmean(x.dvv_mean');
          x.cmp_cc   =nanmean(x.cc_mean') ;
          x.cmp_nmeas =nanmean(x.nmeas')   ;
        end
        x.date=H.dvv.date;
        x.date1=H.dvv.date1;
        x.date2=H.dvv.date2;
        
%         for icmp=1:ncmp 
%           for idate=1:ndate
%             I_cc=find(H.dvv.corrcoef(idate,:,icmp) >= in.cc_min & H.dvv.corrcoef(idate,:,icmp) < in.cc_max);
%             I=intersect(I_dist,I_cc);
%             if ~isempty(I)
%              x.dvv_mean(idate,icmp)= mean(H.dvv.dvv(idate,I,icmp))     ;
%              x.dvv_med(idate,icmp) = median(H.dvv.dvv(idate,I,icmp))   ;
%              x.cc_mean(idate,icmp) = mean(H.dvv.corrcoef(idate,I,icmp));
%              x.nmeas(idate,icmp)   = numel(I)                          ;
%              %x.dvv(idate,I,icmp)   = H.dvv.dvv(idate,I,icmp)           ;
%              x.id=H.id(:,I);
% 
%              x.dvv=H.dvv.dvv(:,I);
%              x.index_dvv =I;
%              x.lon=H.lon(:,I);
%              x.lat=H.lat(:,I);
%             end
%           end
%           x.cmp_dvv  =mean(x.dvv_mean');
%           x.cmp_cc   =mean(x.cc_mean') ;
%           x.cmp_nmeas=mean(x.nmeas')   ;
%         end
    

        
        

        %now : compute rms value : 
        x.rms= zeros(ndate,ncmp)             ;
        wc=1./mean([H.dvv.in.p1 H.dvv.in.p2]); %Hz
        T= 1./(H.dvv.in.p2-H.dvv.in.p1)      ; %T [Hz]
        dist_mean=mean(H.dvv.dist(I_dist))       ; %0 for AC
        
        t1_mean=dist_mean/H.dvv.in.v1+H.dvv.in.coda_dp*H.dvv.in.p2;
        t2_mean=t1_mean+H.dvv.in.tf;%h.mt.it(1).tf;
        t1_mean=double(t1_mean);
        t2_mean=double(t2_mean);
        
        for icmp =1 : ncmp 
          rms1= sqrt(double((6*T*sqrt(pi/2))/(wc^2*(t2_mean^3-t1_mean^3))))  ;
          rms2= (sqrt(double(1-(x.cc_mean(:,icmp).^2))))./(2*x.cc_mean(:,icmp));
          x.rms(:,icmp)=rms1*rms2./sqrt(x.nmeas(:,icmp))             ;
        end
        x.rms(isinf(x.rms))=nan;
        x.cmp_rms=nanmean(x.rms');
 end
  