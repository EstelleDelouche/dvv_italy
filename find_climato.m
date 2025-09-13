function [climato_close, Distance_target ,all_sta_close,new_F] = find_climato(target)

                addpath('/home/delouche/Documents/PHD/Code_Romeo/');   
                name_clima = ['stations_list.csv'];

                %name_clima = ['GPS_in_Greece.csv'];
                path_cli='/home/delouche/Documents/PHD/meteo_Greece/';
                filename =  [path_cli name_clima] ;
                F=readtable(filename);

                new_F= []; % new File Events
                Var=[];

                %

                for i=1:length(F.StationName)
                    distance = my_distance(target(2), target(1), F.Latitude(i), F.Longitude(i));

                        if distance <= 50%km
                          new_F=[new_F ; F(i,:)];
                          Var=[Var;distance];
                        end

                end

                new_F.Distance_target=Var; % distance events - station

                %if ~isempty(new_F)==0

                % STATIONS- BYTES
                        filesize=[];
                        s=[];
                        test=[];

                        for i=1:size(new_F,1)
                        test=[lower(new_F.StationName{i}) '.csv'];
                            try
                            s= dir([path_cli test]);   
                            filesize = s.bytes   ;
                            new_F.Bytes(i)=filesize;
                            catch ME
                            end
                        end

                        [C,I]=sort(new_F.Distance_target);
                        [A,J]= sort(new_F.Bytes,'descend');
                        
                        try 
                        P=intersect(I(1),J(1));
                        catch ME
                        end
                        
                        try 
                        P=intersect(I(1:2),J(1:2));
                        catch ME
                        end
                        
                        
                        try 
                        P=intersect(I(1:3),J(1:3));
                        catch ME
                        end
                        
                        try 
                        P=intersect(I(1:5),J(1:5));
                        catch ME
                        end
                        
                        try 
                        P=intersect(I(1:15),J(1:15));
                        catch ME
                        end
                        
                        climato_close =[lower(new_F.StationName{P(1)}) '.csv']; %clima

                        %climato_close =[upper(new_F.Sta{P(1)}) '.csv']; %gps
                        Distance_target = new_F.Distance_target(P(1));
                        all_sta_close=P;
            %    else
               
             %   end
                
end
                        


