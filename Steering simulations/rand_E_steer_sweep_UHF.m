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
fcUHF=435e6;
c = physconst ('LightSpeed');
k_U=2*pi*fcUHF/c;
load Ant_UHF.mat AntUHF


% Random Array
Coord_uni=[0	0	-9.7408	9.1285	-8.8082	0.83718	7.9909	-5.6948	10.947	2.6929	4.571	-3.779	-4.832	6.6344	-5.2893	-2.0828	-0.62662	-11.526	4.6927	7.9423;
0	-5.2	-4.6219	-4.5975	3.1818	-10.619	8.6405	-0.98614	0.48161	7.9531	0.65703	8.4631	-5.5095	-8.7405	-10.144	4.3468	11.911	-0.48456	-3.8481	3.7276;
-0.68	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0	0];
x20=Coord_uni(1,:);
y20=Coord_uni(2,:);
z20=Coord_uni(3,:);

%Array Factor and properties for 20 element array

Az_Mech=0; %Mechanical Azimuthal Steering
El_Mech=90;  %Mechanical Elevation Steering
Az_Elec=0; %Electronic Azimuthal Steering
Az_st_ind=find(Az==Az_Elec);
%
ax = rotz(Az_Mech)*roty(90-El_Mech);
NewAntUHF = rotpat(AntUHF,Az,El,ax);
NewAntUHF_l = 10.^(NewAntUHF/10);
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
    AF20(:,:,i)=arrayFm(k_U,x20,y20,z20,phi,theta,Az_Elec,El_Elec(i)); %array factor calculation
    pat20(:,:,i)= AF20(:,:,i).*NewAntUHF_l;
    V20(:,:,i)=10 * log10(pat20(:,:,i));
    
    MLS_data= MSL_extractor(V20(:,:,i),Az_Elec,El_Elec(i),Az,El,y20);
    SLhp_data = SLhalfpower(V20(:,:,i), Az, Az_Elec, El, El_Elec(i), y20);
    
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

figure(2)
plot(1:91, ML_series,'-','Color', 'r', 'LineWidth', 2)
hold on
plot(1:91, SL_series,'-','Color', 'b', 'LineWidth', 2)
plot(1:91, SLmax, '-', 'Color', [0.5, 0, 0.5], 'LineWidth', 2) 
plot(1:91, MLC_avg_dB,'-','Color', 'm', 'LineWidth', 2)
plot(1:91, Fmean, '-', 'Color', 'g', 'LineWidth', 2)
plot(1:91, Omegahp, '-', 'Color', 'c', 'LineWidth', 2)
xlabel('Elevation Steering Angle [\circ]', 'FontSize', 15)
ylabel('Amplitude', 'FontSize', 15)
ylim([-15 max(Fmean)])
xlim([1 90])
xticks([0 10 20 30 40 50 60 70 80 90])
xticklabels({'90', '80', '70', '60', '50', '40', '30', '20', '10', '0'})
legend({'ML [dBi]',...
    ['\langleSL(\phi)\rangle [dBi] | \cap: ',num2str(SL_deg_ints),'\circ, ',num2str(SL_amp_ints,3),' dBi | \Delta\theta=',num2str(2*(90-SL_deg_ints)),'\circ'],...
    ['SL_{max} [dBi] | \cap: ',num2str(SLm_deg_ints),'\circ, ',num2str(SLm_amp_ints,3),' dBi | \Delta\theta=',num2str(2*(90-SLm_deg_ints)),'\circ'],...
    'MLC ratio [dBi]',...
    'BW_{HP} [\circ]', '\Omega_{SL>HP} [sr]'}, ...
    "Location", "southwest", "FontSize", 10)
grid on
hold off
% save('Rand_Es_U.mat',"ML_series","SL_series","MLC_avg_dB","SLmax","Fmean","Omegahp")

%%

% Mirror data to go from 180 to 90
ML_series_left  = flip(ML_series);
SLmax_left      = flip(SLmax);

% Combine with original (90 to 0)
ML_series_full  = [ML_series_left(1:end-1), ML_series];
SLmax_full      = [SLmax_left(1:end-1), SLmax];

% Define angle vector:
angles = [180:-1:91, 90:-1:0];

figure(2)
clf

% Subplot 1: Line plot of ML and SLmax
% subplot(2,1,1)
plot(angles, ML_series_full, '-', 'Color', 'r', 'LineWidth', 1)
hold on
plot(angles, SLmax_full, '-', 'Color', 'b', 'LineWidth', 1)
xlabel('Elevation Steering Angle [\circ]', 'FontSize', 15)
ylabel('Amplitude [dBi]', 'FontSize', 15)
xticklabels(string(angles(1:20:end)))

% Horizontal dashed line and delta-theta annotation
[SLm_deg_ints,SLm_amp_ints] = MLSLinter(ML_series,SLmax);
x_line = [180 - SLm_deg_ints - 1, SLm_deg_ints + 1];
y_line = [SLm_amp_ints, SLm_amp_ints];
plot(x_line, y_line, 'k', 'LineWidth', 1)
xline(x_line(1),'k', 'LineWidth', 1)
xline(x_line(2),'k', 'LineWidth', 1)

% Text annotation
x_text = mean(x_line);
y_text = SLm_amp_ints - 1;  % adjust if needed
text(x_text, y_text, '\Delta\theta [\circ]', ...
    'HorizontalAlignment', 'center', 'FontSize', 12, 'Color', 'k')

ylim([0 27])
legend('ML','SL', ...
    "Location", "northwest", "FontSize", 10)
grid on
hold off

% subplot(2,1,2)
figure(3)
% Parameters
azimuths = 0:45:315;                % Azimuth angles (degrees)
elevations = 90:-5:0;              % Elevation angles (degrees)
r = 1;                              % Arrow length

% Antenna base
x_positions = 0;
y_positions = 0;
z_positions = 0;

% Trail storage
tip_x = [];
tip_y = [];
tip_z = [];

% Compute trail and keep final arrow direction
for az = azimuths
    for el = elevations
        theta = deg2rad(el);
        phi = deg2rad(az);
        x_arrow = r * cos(theta) * cos(phi);
        y_arrow = r * cos(theta) * sin(phi);
        z_arrow = r * sin(theta);

        tip_x(end+1) = x_arrow;
        tip_y(end+1) = y_arrow;
        tip_z(end+1) = z_arrow;

        if el == elevations(end)
            tip_x(end+1) = NaN;
            tip_y(end+1) = NaN;
            tip_z(end+1) = NaN;
        end
    end
end

% Plot final frame


xlabel('X'); ylabel('Y'); zlabel('Z');
axis([-1 1 -1 1 0 2]);
view(45,30); % fixed 3D view
hold on
grid
% Draw antenna base
plot3([0 0], [0 0], [0 0.5], 'k', 'LineWidth', 4);    % vertical stick
plot3([-0.3 0.3], [0 0], [0.5 0.5], 'k', 'LineWidth', 4); % top cross

% Draw final arrow (last direction)
final_arrow_idx = find(~isnan(tip_x), 1, 'last');
quiver3(0, 0, 0, tip_x(final_arrow_idx), tip_y(final_arrow_idx), tip_z(final_arrow_idx), ...
    0, 'Color', [0 0.8 0], 'LineWidth', 2, 'MaxHeadSize', 0.3);

% Plot trail
plot3(tip_x, tip_y, tip_z, 'b.-', 'LineWidth', 1.5);
zlim([0 1])

%%
% %%
% save('Rand_Es_U.mat',"ML_series","SL_series","skyG","SLmax","Fmean","Omegahp",...
%      "SL_deg_ints","SL_amp_ints","SLm_deg_ints","SLm_amp_ints","SkyG_deg_ints","SkyG_amp_ints")

%%
% filename = 'EsteerUHF-halfpower.gif'; % GIF output file

theta_p = linspace(0, 2*pi, 361); % Full circle angles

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
    
    % Subplot 1: With suppression
    subplot(1, 2, 1);
    CBPslicePlotter(Vuhf_suppressed, Az, El, dEl, 0, 'b');
    title(sprintf('Suppressed \\theta = %d°', El_Elec(angle)));
    hold on;
    
    % Plot half-power circle
    MLhp(angle) = 10 * log10(0.5 * 10.^((ML_series(angle)) / 10));
    radius(angle, :) = MLhp(angle) * ones(size(theta_p));
    polarplot(theta_p, radius(angle, :), 'r', 'LineWidth', 0.1);
    hold off;

    % Subplot 2: Without suppression (original)
    subplot(1, 2, 2);
    CBPslicePlotter(Vuhf_original, Az, El, dEl, 0, 'k');
    title(sprintf('Original \\theta = %d°', El_Elec(angle)));
    hold on;
    polarplot(theta_p, radius(angle, :), 'r', 'LineWidth', 0.1);
    hold off;

    drawnow;

    % Capture frame for GIF (optional)
    frame = getframe(gcf);
    im = frame2im(frame);
    [imind, cm] = rgb2ind(im, 256);

    % % Uncomment to save to GIF
    % if angle == 1
    %     imwrite(imind, cm, filename, 'gif', 'Loopcount', inf, 'DelayTime', 0.1);
    % else
    %     imwrite(imind, cm, filename, 'gif', 'WriteMode', 'append', 'DelayTime', 0.1);
    % end
end

disp('GIF saved successfully.');
