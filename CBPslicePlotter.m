function CBPslicePlotter(Vuhf, Az, El, dEl, Az_Elec, color)
% CBPslicePlotter - Plots full elevation cut at a fixed azimuth and its opposite
%
% Inputs:
%   Vuhf     : Beam pattern [El x Az] in dB
%   Az       : Azimuth angles vector (deg)
%   El       : Elevation angles vector (deg)
%   dEl      : Elevation step (deg)
%   Az_Elec  : Fixed azimuth for the cut (deg)
%   color    : Line color, e.g., 'b', 'r'

% --- Find indices for Az and Az+180 ---
[ang1U, ang2U] = AzPair(Az, Az_Elec);

% --- Extract elevation cuts ---
elevationCutPattern1 = Vuhf(:, ang1U);
elevationCutPattern2 = Vuhf(:, ang2U);

% --- Convert elevation to polar angle for polar plot ---
theta1 = deg2rad(El);            % Az_Elec side
theta2 = -deg2rad(90:dEl:270);            % Opposite side (mirrored)

% --- Plot both halves ---

polarplot(theta1, elevationCutPattern1, color, 'LineWidth', 1);
hold on;
polarplot(theta2, elevationCutPattern2, color, 'LineWidth', 1);

% --- Customize polar plot ---
peakGain = max(Vuhf(:));
minGain=min(Vuhf(:));
rlim([0.5*minGain, peakGain]);   % main lobe at top, 60 dB dynamic range

% rlim([min([elevationCutPattern1; elevationCutPattern2]), ...
%       max([elevationCutPattern1; elevationCutPattern2])]);
ax1 = gca;
ax1.ThetaZeroLocation = 'right';  % Adjust the 0 degrees to be at the right
% ax.ThetaDir = 'clockwise';
title(['Elevation Cut at Az = ', num2str(Az_Elec), '°']);

end


% --- Helper function to find azimuth pair ---
function [idx1, idx2] = AzPair(AzVec, AzReq)
    % Find nearest index for requested azimuth
    [~, idx1] = min(abs(AzVec - AzReq));

    % Find azimuth 180° away
    AzOpp = AzReq + 180;
    if AzOpp > 180
        AzOpp = AzOpp - 360;
    elseif AzOpp < -180
        AzOpp = AzOpp + 360;
    end
    [~, idx2] = min(abs(AzVec - AzOpp));
end



% function CBPslicePlotter(Vuhf,Az,El,dEl,Az_Elec,color)
% % % Define the azimuthal angle you want to plot (in degrees)
% % desiredAzimuth = Az_Elec;  % Change this to the desired azimuth angle
% % AzUC1=Az_Elec;
% % % Find the index of the desired azimuth angle in the 'Az' array
% % ang1U = find(Az == desiredAzimuth);
% % 
% % % Extract the elevation cut beam pattern for the specified azimuth angle
% % % elevationCutPattern = Vuhf(:, ang1U);
% % elevationCutPattern = Vuhf(:, ang1U);
% % 
% % % Determine the index for the azimuthal angle that is 180 degrees away
% % PhiThetaU1 = azel2phitheta([AzUC1;10],false);
% % PhiUC1=PhiThetaU1(1,1)+180;
% % if PhiUC1>360    
% %     azelU1= phitheta2azel([PhiUC1-360;0],false);
% % else 
% %    azelU1= phitheta2azel([PhiUC1;0],false);
% % end
% % AzUC2=azelU1(1,1);
% % ang2U=find(Az==(AzUC2));
% 
% 
% [ang1U,ang2U] = AzPair(Az,Az_Elec);
% % Extract the elevation cut beam pattern for the specified azimuth angle
%  elevationCutPattern = Vuhf(:, ang1U);
% % Extract the elevation cut beam pattern for the azimuth 180 degrees away
% 
% elevationCutPattern2 = Vuhf(:, ang2U);
% 
% % Create a full set of elevation angles to cover the entire vertical slice
% fullEl = deg2rad(El);
% 
% 
% 
% % Create a polar plot for the full vertical slice
% 
% 
% polarplot((fullEl), elevationCutPattern, color, 'LineWidth', 1);
% 
% hold on
% theta_2U=-deg2rad(90:dEl:270);
% polarplot(theta_2U,elevationCutPattern2 , color, 'LineWidth', 1);
% 
% % Customize the polar plot
% % title(['Full Elevation Cut Beam Pattern at Azimuth = ' num2str(desiredAzimuth) ' degrees']);
% min_tU=[min(Vuhf(:,ang1U)) min(Vuhf(:,ang1U))];
% max_tU=[max(Vuhf(:,ang1U)) max(Vuhf(:,ang1U))];
% rlim([min(min_tU) (max(max_tU))])
% % rlim([-60 27])
% ax1 = gca;
% ax1.ThetaZeroLocation = 'right';  % Adjust the 0 degrees to be at the right
% 
% end
% 
% function [AzIdx1,AzIdx2] = AzPair(Az,Az_Elec)
% % Define the azimuthal angle you want to plot (in degrees)
% desiredAzimuth = Az_Elec;  % Change this to the desired azimuth angle
% AzUC1=Az_Elec;
% 
% % Find the index of the desired azimuth angle in the 'Az' array
% AzIdx1 = find(Az == desiredAzimuth);
% 
% 
% % Determine the index for the azimuthal angle that is 180 degrees away
% PhiThetaU1 = azel2phitheta([AzUC1;10],false);
% PhiUC1=PhiThetaU1(1,1)+180;
% if PhiUC1>360    
%     azelU1= phitheta2azel([PhiUC1-360;0],false);
% else 
%    azelU1= phitheta2azel([PhiUC1;0],false);
% end
% Az2=azelU1(1,1);
% AzIdx2=find(Az==(Az2));
% end