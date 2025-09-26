%Main Lobe and SideLobe Iteration
clear; clear all.; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'
%General Parameters
theta = linspace(-90, 90, 361); % Elevation angles from 0 to 180 degrees
phi = linspace(-180, 180, 361); % Azimuth angles from 0 to 360 degrees
dAz=1;
dEl=0.5;
Az=-180:dAz:180;
El=-90:dEl:90;
% X-band frequency setup
fcX=8.4145e9; %X-band frequency
c = physconst('LightSpeed'); % speed of light
k_X=2*pi*fcX/c; % X-band wave number
lbX=c/fcX;
% Load patch antenna beam pattern
load Ant_Patch_X.mat Ant_Patch_X
load CoordX_Rand.mat


%Array Factor and properties for 20 element array

Az_Mech=0; %Mechanical Azimuthal Steering
El_Mech=90;  %Mechanical Elevation Steering
Az_Elec=0; %Electronic Azimuthal Steering
Az_st_ind=find(Az==Az_Elec);
%
ax = rotz(Az_Mech)*roty(90-El_Mech);
NewAntX= rotpat(Ant_Patch_X,Az,El,ax);
NewAntX_l = 10.^(NewAntX/10);
%Quantities to iterize
%%%
El_Elec=zeros(1,90);
AF20=zeros(length(phi),length(theta));

pat20=AF20;
V20=pat20;
SideLobe20=zeros(90,length(Az));
MainLobe20=SideLobe20;
ML_series=zeros(1,90);
SL_series=zeros(1,90);
ind20=SideLobe20;
bw20=ind20;
skyG=zeros(1,90);
MLC_avg_dB=skyG;
MLB_avg_dB=skyG;
SLhp=skyG;
Omegahp=skyG;

SLmax=skyG;
FWHM=zeros(90,length(Az));
Fmean=skyG;

for i=1:91
    El_Elec(i)=91-i;  %Electronic Elevation Steering
    AF20(:,:,i)=arrayFm(k_X,xrand,yrand,zrand,phi,theta,Az_Elec,El_Elec(i)); %array factor calculation
    pat20(:,:,i)= AF20(:,:,i).*NewAntX_l;
    V20(:,:,i)=10 * log10(pat20(:,:,i));
    
    MLS_data= MSL_extractor(V20(:,:,i),Az_Elec,El_Elec(i),Az,El,yrand);
    SLhp_data = SLhalfpower(V20(:,:,i), Az, Az_Elec, El, El_Elec(i), yrand);
    
    MainLobe20(i, :) = MLS_data.MainLobe;
    SideLobe20(i, :) = MLS_data.SideLobe;
    ind20(i, :) = MLS_data.ind;
    bw20(i, :) = MLS_data.bw;
    FWHM(i, :) = MLS_data.FWHM;
    
    Omegahp(i)=SLhp_data.Omega_sidelobe;
    MLC_avg_dB(i)=SLhp_data.MLC_avg_dB;
    MLB_avg_dB(i)=SLhp_data.MLB_avg_dB;
    ML_series(i)=MainLobe20(i,Az_st_ind);
    SL_series(i)=10*log10(mean(10.^(SideLobe20(i,:)/10)));
    
    SLmax(i)=max(SideLobe20(i,:));
    Fmean(i)=mean(FWHM(i,:));
  
    clf; % Clear current figure
    Vbp_back(:,:,i)=SLhp_data.Vbp_back;
    CBPslicePlotter(Vbp_back(:,:,i), Az, El, dEl, 0, 'b');
    title(sprintf('Original \\theta = %d°', El_Elec(i)));
    

    drawnow;
    
    i
end

[SL_deg_ints,SL_amp_ints] = MLSLinter(ML_series,SL_series);
[SLm_deg_ints,SLm_amp_ints] = MLSLinter(ML_series,SLmax);
[SkyG_deg_ints,SkyG_amp_ints] = MLSLinter(ML_series,MLC_avg_dB);
%%
figure(1)
plot(1:91, ML_series,'-','Color', 'r', 'LineWidth', 2)
hold on
plot(1:91, SL_series,'-','Color', 'b', 'LineWidth', 2)
plot(1:91, SLmax, '-', 'Color', [0.5, 0, 0.5], 'LineWidth', 2) 
plot(1:91, MLC_avg_dB,'-','Color', 'm', 'LineWidth', 2)
plot(1:91, Fmean, '-', 'Color', 'g', 'LineWidth', 2)
plot(1:91, Omegahp, '-', 'Color', 'c', 'LineWidth', 2)
xlabel('Elevation Steering Angle [\circ]', 'FontSize', 15)
ylabel('Amplitude', 'FontSize', 15)
ylim([0 35])
xlim([1 90])
title('Electronic Steering PatchX: Random Array')
xticks([0 10 20 30 40 50 60 70 80 90])
xticklabels({'90', '80', '70', '60', '50', '40', '30', '20', '10', '0'})
legend({'ML [dBi]',...
    ['\langleSL(\phi)\rangle [dBi] | \cap: ',num2str(SL_deg_ints),'\circ, ',num2str(SL_amp_ints,3),' dBi | \Delta\theta=',num2str(2*(90-SL_deg_ints)),'\circ'],...
    ['SL_{max} [dBi] | \cap: ',num2str(SLm_deg_ints),'\circ, ',num2str(SLm_amp_ints,3),' dBi | \Delta\theta=',num2str(2*(90-SLm_deg_ints)),'\circ'],...
    'MLC ratio [dBi]',...
    'BW_{HP} [\circ]', '\Omega_{SL>HP} [sr]'}, ...
    "Location", "northeast", "FontSize", 10)
grid on
hold off
save('Rand_Es_X.mat',"ML_series","SL_series","MLC_avg_dB","SLmax","Fmean","Omegahp")

%%

% % Mirror data to go from 180 to 90
% ML_series_left  = flip(ML_series);
% SLmax_left      = flip(SLmax);
% 
% % Combine with original (90 to 0)
% ML_series_full  = [ML_series_left(1:end-1), ML_series];
% SLmax_full      = [SLmax_left(1:end-1), SLmax];
% 
% % Define angle vector:
% angles = [180:-1:91, 90:-1:0];
% 
% figure(2)
% clf
% 
% % Subplot 1: Line plot of ML and SLmax
% % subplot(2,1,1)
% plot(angles, ML_series_full, '-', 'Color', 'r', 'LineWidth', 1)
% hold on
% plot(angles, SLmax_full, '-', 'Color', 'b', 'LineWidth', 1)
% xlabel('Elevation Steering Angle [\circ]', 'FontSize', 15)
% ylabel('Amplitude [dBi]', 'FontSize', 15)
% xticklabels(string(angles(1:20:end)))
% 
% % Horizontal dashed line and delta-theta annotation
% [SLm_deg_ints,SLm_amp_ints] = MLSLinter(ML_series,SLmax);
% x_line = [180 - SLm_deg_ints - 1, SLm_deg_ints + 1];
% y_line = [SLm_amp_ints, SLm_amp_ints];
% plot(x_line, y_line, 'k', 'LineWidth', 1)
% xline(x_line(1),'k', 'LineWidth', 1)
% xline(x_line(2),'k', 'LineWidth', 1)
% 
% % Text annotation
% x_text = mean(x_line);
% y_text = SLm_amp_ints - 1;  % adjust if needed
% text(x_text, y_text, '\Delta\theta [\circ]', ...
%     'HorizontalAlignment', 'center', 'FontSize', 12, 'Color', 'k')
% 
% ylim([0 27])
% legend('ML','SL', ...
%     "Location", "northwest", "FontSize", 10)
% grid on
% hold off
% 
% % subplot(2,1,2)
% figure(3)
% % Parameters
% azimuths = 0:45:315;                % Azimuth angles (degrees)
% elevations = 90:-5:0;              % Elevation angles (degrees)
% r = 1;                              % Arrow length
% 
% % Antenna base
% x_positions = 0;
% y_positions = 0;
% z_positions = 0;
% 
% % Trail storage
% tip_x = [];
% tip_y = [];
% tip_z = [];
% 
% % Compute trail and keep final arrow direction
% for az = azimuths
%     for el = elevations
%         theta = deg2rad(el);
%         phi = deg2rad(az);
%         x_arrow = r * cos(theta) * cos(phi);
%         y_arrow = r * cos(theta) * sin(phi);
%         z_arrow = r * sin(theta);
% 
%         tip_x(end+1) = x_arrow;
%         tip_y(end+1) = y_arrow;
%         tip_z(end+1) = z_arrow;
% 
%         if el == elevations(end)
%             tip_x(end+1) = NaN;
%             tip_y(end+1) = NaN;
%             tip_z(end+1) = NaN;
%         end
%     end
% end
% 
% % Plot final frame
% 
% 
% xlabel('X'); ylabel('Y'); zlabel('Z');
% axis([-1 1 -1 1 0 2]);
% view(45,30); % fixed 3D view
% hold on
% grid
% % Draw antenna base
% plot3([0 0], [0 0], [0 0.5], 'k', 'LineWidth', 4);    % vertical stick
% plot3([-0.3 0.3], [0 0], [0.5 0.5], 'k', 'LineWidth', 4); % top cross
% 
% % Draw final arrow (last direction)
% final_arrow_idx = find(~isnan(tip_x), 1, 'last');
% quiver3(0, 0, 0, tip_x(final_arrow_idx), tip_y(final_arrow_idx), tip_z(final_arrow_idx), ...
%     0, 'Color', [0 0.8 0], 'LineWidth', 2, 'MaxHeadSize', 0.3);
% 
% % Plot trail
% plot3(tip_x, tip_y, tip_z, 'b.-', 'LineWidth', 1.5);
% zlim([0 1])
% 
% %%
% % %%
% % save('Rand_Es_U.mat',"ML_series","SL_series","skyG","SLmax","Fmean","Omegahp",...
% %      "SL_deg_ints","SL_amp_ints","SLm_deg_ints","SLm_amp_ints","SkyG_deg_ints","SkyG_amp_ints")
% 
% %%
filename = 'EsteerX-halfpower.gif'; % GIF output file

theta_p = linspace(0, 2*pi, 361); % Full circle angles
figure(2)
for angle = 1:91
    clf; % Clear current figure

    % Elevation steering angle (your convention)
    El_Elec(angle) = 91 - angle;

    % Find elevation index
    El_ind = find(El == El_Elec(angle));

    % Extract original beam pattern slice
    Vuhf_original = V20(:, :, angle); % dimensions: El x Az

    % Copy to create a version for suppression
    Vuhf_suppressed = Vuhf_original;

    % Calculate half-power beamwidth (in index space)
    half_bw = ceil(FWHM(angle));

    % Define elevation range to suppress
    el_start = max(1, El_ind - half_bw);
    el_end = min(length(El), El_ind + half_bw);

    % Suppress main lobe across all azimuths
    Vuhf_suppressed(el_start:el_end, :) = eps;

    % % Subplot 1: With suppression
    % subplot(1, 2, 1);
    % CBPslicePlotter(Vuhf_suppressed, Az, El, dEl, 0, 'b');
    % title(sprintf('Suppressed \\theta = %d°', El_Elec(angle)));
    % hold on;

    % Plot half-power circle
    MLhp(angle) = 10 * log10(0.5 * 10.^((ML_series(angle)) / 10));
    radius(angle, :) = MLhp(angle) * ones(size(theta_p));
    % polarplot(theta_p, radius(angle, :), 'r', 'LineWidth', 0.1);
    % hold off;

    % Subplot 2: Without suppression (original)
    % subplot(1, 2, 2);
    CBPslicePlotter1(Vuhf_original, Az, El, dEl, 0, 'k',ML_series(1));
    title(sprintf('Original \\theta = %d°', El_Elec(angle)));
    hold on;
    polarplot(theta_p, radius(angle, :), 'r', 'LineWidth', 0.1);
    hold off;

    drawnow;

    % Capture frame for GIF (optional)
    frame = getframe(gcf);
    im = frame2im(frame);
    [imind, cm] = rgb2ind(im, 256);

    % Uncomment to save to GIF
    if angle == 1
        imwrite(imind, cm, filename, 'gif', 'Loopcount', inf, 'DelayTime', 0.1);
    else
        imwrite(imind, cm, filename, 'gif', 'WriteMode', 'append', 'DelayTime', 0.1);
    end
end

disp('GIF saved successfully.');


function CBPslicePlotter1(Vuhf, Az, El, dEl, Az_Elec, color,peakGain)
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

minGain=min(Vuhf(:));
rlim([minGain, peakGain]);   % main lobe at top, 60 dB dynamic range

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



