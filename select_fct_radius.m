function result=select_fct_radius(radius,B, final_m)

    % compute mean dvv or corrcoeff depending on the radius around stations
    % AIM: be able to create map with meshgrid and interp
    
    
    
    %GIVE GOOD FORMAT NAME STATIONS
%     allC= strcat(T{:,2:4});
%     newStr = pad(allC(:,3),2,'left','0');
%     allC(:,3)=newStr;
%     new=join(allC,".");
    new=table2cell(B(:,1));
    final_=[];    

    test=zeros(239,1);
    
    %LOOP ON STATIONS NAME + MEAN CC
    for k = 1:size(new,1)
     Index = find(contains(final_m.id(1,:),new(k)));
     Index2 = find(contains(final_m.id(2,:),new(k)));
%     disp(k)
%     disp(Index)

INDEX=[Index Index2];
INDEX=unique(INDEX);
 cc=final_m.cc_diff_y(INDEX); 
 
        new_index = final_m.dist(INDEX)<radius;
       % disp(new_index) 
        mean_(k)= nanmean(cc(new_index));
       %disp(mean_)

       %final_=[final_ mean_];
       %test(k,1)=categorical(new(k));

       
    end
    

    
     result=mean_;
            
    
    
    
    
end
