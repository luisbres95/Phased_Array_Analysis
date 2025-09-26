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
Az_Elec=0; %Electronic Azimuthal Steering
Az_st_ind=find(Az==Az_Elec);
%Quantities to iterize
%%%
El_Elec=zeros(1,90);
AF20=zeros(length(phi),length(theta));
El_Mech=zeros(1,90);
ax=zeros(3,3);
NewAntX=zeros(length(phi),length(theta));
NewAntX_l=NewAntX;
pat20=AF20;
V20=AF20;
SideLobe20=zeros(90,length(Az));
MainLobe20=SideLobe20;
ML_series=zeros(1,90);
SL_series=zeros(1,90);
ind20=SideLobe20;
bw20=ind20;
skyG=zeros(1,90);
Spread=skyG;
SLmax=skyG;
SLhp=skyG;
Omegahp=skyG;
FWHM=zeros(90,length(Az));
Fmean=skyG;
Fdiff=skyG;
MLC_avg_dB=skyG;
for i=1:91
    El_Elec(i)=91-i;  %Electronic Elevation Steering
    El_Mech(i)=91-i;  %Mechanical Elevation Steering
    ax(:,:,i) = rotz(Az_Mech)*roty(90-El_Mech(i));%axis of rotation for mech steering
    NewAntX(:,:,i)= rotpat(Ant_Patch_X,Az,El,ax(:,:,i));%new antenna rotation
    NewAntX_l(:,:,i)=10.^(NewAntX(:,:,i)/10);
    AF20(:,:,i)=arrayFm(k_X,xrand,yrand,zrand,phi,theta,Az_Elec,El_Elec(i)); %array factor calculation
    pat20(:,:,i)= AF20(:,:,i).*NewAntX_l(:,:,i);
    V20(:,:,i)=10*log10(pat20(:,:,i));
    MLS_data = MSL_extractor(V20(:,:,i),Az_Elec,El_Elec(i),Az,El,yrand);
    SLhp_data = SLhalfpower(V20(:,:,i), Az, Az_Elec, El, El_Elec(i), yrand);

    MainLobe20(i, :) = MLS_data.MainLobe;
    SideLobe20(i, :) = MLS_data.SideLobe;
    ind20(i, :) = MLS_data.ind;
    bw20(i, :) = MLS_data.bw;
    FWHM(i, :) = MLS_data.FWHM;
    skyG(i) = MLS_data.skyG;
    Omegahp(i)=SLhp_data.Omega_sidelobe;
    MLC_avg_dB(i)=SLhp_data.MLC_avg_dB;
    
    ML_series(i)=MainLobe20(i,Az_st_ind);
    SL_series(i)=10*log10(mean(10.^(SideLobe20(i,:)/10)));
    
    SLmax(i)=max(SideLobe20(i,:));
    Fmean(i)=mean(FWHM(i,:));
    
    i
end

figure(1)
plot(1:91, ML_series,'-','Color', 'r', 'LineWidth', 2)
hold on
plot(1:91, SL_series,'-','Color', 'b', 'LineWidth', 2)
plot(1:91, MLC_avg_dB,'-','Color', 'm', 'LineWidth', 2)
plot(1:91, SLmax, '-', 'Color', [0.5, 0, 0.5], 'LineWidth', 2) 
plot(1:91, Fmean, '-', 'Color', 'g', 'LineWidth', 2)
plot(1:91, Omegahp, '-',  'Color', 'c', 'LineWidth', 2)
ylim([0 max(ML_series)+11])
xlim([1 90])
grid
xticks([0 10 20 30 40 50 60 70 80 90])
xticklabels({'90', '80', '70', '60', '50', '40', '30', '20', '10', '0'})
% title('Main Lobe and Side Lobe Electronic Steering Sweep','FontSize',15)
xlabel('Elevation Steering Angle [\circ]','FontSize',15)
ylabel('Amplitude','FontSize',15)
legend({'ML [dBi]',...
    '\langleSL(\phi)\rangle [dBi]',...
    'MLC ratio [dBi]',...
    'SL_{max} [dBi]',...
    'BW_{HP} [\circ]', '\Omega_{SL>HP} [sr]'}, ...
    "Location", "northeast", "FontSize", 10,NumColumns=2)
hold off
% save('Rand_EMsData_X.mat',"ML_series","SL_series","MLC_avg_dB","SLmax","Fmean","Omegahp")


angle=30;
Vuhf=V20(:,:,angle);
MLS_data0= MSL_extractor(Vuhf,Az_Elec,60,Az,El,yrand);
SL0=MLS_data0.SideLobe;
ML0=MLS_data0.MainLobe;

% figure(2)
% yline(ML_series(30),'r')
% hold on
% plot(Az,SL0,'b')
% ylabel('Amplitude [dBi]','FontSize',15)
% ylim([5 28])
% xlim([min(Az) max(Az)])
% % title("Main/Side Lobe Angular Magnitude Electronic Beam Steering at \theta=60°",'FontSize',15)
% xlabel('Azimuthal Angle','FontSize',15)
% legend({'Main Lobe','Side Lobe'},"Location","northeast","FontSize",15);
% grid
% hold off
% figure(3)
% CBPslicePlotter(Vuhf, Az, El, dEl, 0, 'b');
%%
% %%
% filename = 'EMsteerUHF-halfpower.gif'; % GIF output file
% figure(3);
% theta_p = linspace(0, 2*pi, 361); % Full circle angles
% for angle = 1:90
%     clf; % Clears the entire figure, preventing overlapping plots
% 
%     Vuhf = V20(:,:,angle);
%     CBPslicePlotter(Vuhf, Az, El, dEl, 0, 'b'); 
%     hold on
%     MLhp(angle) = 10*log10(0.5*10.^((ML_series(angle))/10)); % Calculate MLhp
%     radius(angle,:) = MLhp(angle) .* ones(size(theta_p)); % Constant radius for the circle
%     polarplot(theta_p, radius(angle,:), 'r', 'LineWidth', 0.1) % Plot the half-power circle
%     title(sprintf('\\theta Steering Angle = %d°', 91-angle));
%     hold off
%     drawnow; % Force MATLAB to update the figure
% 
%     % Capture the current figure as an image
%     frame = getframe(gcf);
%     im = frame2im(frame);           % Convert frame to image
%     [imind, cm] = rgb2ind(im, 256); % Convert image to indexed color
% 
%     % % Write to GIF file
%     % if angle == 1
%     %     imwrite(imind, cm, filename, 'gif', 'Loopcount', inf, 'DelayTime', 0.1);
%     % else
%     %     imwrite(imind, cm, filename, 'gif', 'WriteMode', 'append', 'DelayTime', 0.1);
%     % end
% end
% 
% disp('GIF saved successfully.');
%%
% angle=70;
% Vuhf=V20(:,:,angle);
% MLS_data0= MSL_extractor(Vuhf,Az_Elec,El_Elec(30),Az,El,y20);
% SL0=MLS_data0.SideLobe;
% ML0=MLS_data0.MainLobe;
% skyG=MLS_data0.skyG;
% figure(2)
% plot(Az,SL0)
% hold on
% plot(Az,ML0,'r')
% yline(mean(skyG),'m')
% ylabel('Amplitude [dBi]','FontSize',15)
% % ylim([min(ML0)-5 max(ML0)+5])
% xlim([min(Az) max(Az)])
% % title("Main/Side Lobe Angular Magnitude Electronic Beam Steering at \theta=60°",'FontSize',15)
% xlabel('Azimuthal Angle','FontSize',15)
% legend({'Side Lobe','Main Lobe','\langleBP(\theta,\phi)\rangle'},"Location","southeast","FontSize",15);
% grid
% hold off

%%




