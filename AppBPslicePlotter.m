function k = AppBPslicePlotter(Fig,Vuhf,Az,El,dEl,Az_Elec)
% Define the azimuthal angle you want to plot (in degrees)
desiredAzimuth = Az_Elec;  % Change this to the desired azimuth angle
AzUC1=Az_Elec;
% Find the index of the desired azimuth angle in the 'Az' array
ang1U = find(Az == desiredAzimuth);

% Extract the elevation cut beam pattern for the specified azimuth angle
% elevationCutPattern = Vuhf(:, ang1U);
elCutPatt = Vuhf(:, ang1U);

% Determine the index for the azimuthal angle that is 180 degrees away
PhiThetaU1 = azel2phitheta([AzUC1;10],false);
PhiUC1=PhiThetaU1(1,1)+180;
if PhiUC1>360    
    azelU1= phitheta2azel([PhiUC1-360;0],false);
else 
   azelU1= phitheta2azel([PhiUC1;0],false);
end
AzUC2=azelU1(1,1);
ang2U=find(Az==(AzUC2));


% Extract the elevation cut beam pattern for the azimuth 180 degrees away
% elevationCutPattern2 = Vuhf(:, ang2U);
elCutPatt2 = Vuhf(:, ang2U);

% Create a full set of elevation angles to cover the entire vertical slice
fullEl = deg2rad(El);
theta_2U=-deg2rad(90:dEl:270);


% Create a polar plot for the full vertical slice

min_tU=[min(Vuhf(:,ang1U)) min(Vuhf(:,ang1U))];
max_tU=[max(Vuhf(:,ang1U)) max(Vuhf(:,ang1U))];
hold(Fig,'on')
p1=polarplot(Fig,fullEl,elCutPatt);
p1.Color = 'b';

% title(Fig,['UHF Elevation Pattern at Az: ',num2str(AzUC1),'°'])
rlim(Fig,[min(min_tU) (max(max_tU))])
p2=polarplot(Fig,theta_2U,elCutPatt2);
p2.Color='b';


hold(Fig,'off')


end