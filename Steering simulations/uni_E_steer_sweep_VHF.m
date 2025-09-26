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
fcVHF=145e6;
c = physconst ('LightSpeed');
k_V=2*pi*fcVHF/c;

load Ant_VHF.mat AntVHF

%Uniform Array
Coord_uni=[0 3 6 9 0 3 6 9 0 3 6 9 0 3 6 9 0 3 6 9;...
                0 0 0 0 3 3 3 3 6 6 6 6 9 9 9 9 12 12 12 12;...
                0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0];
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
NewAntVHF = rotpat(AntVHF,Az,El,ax);
NewAntVHF_l = 10.^(NewAntVHF/10);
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
Omegahp=skyG;
SLmax=skyG;
FWHM=zeros(90,length(Az));
Fmean=skyG;
MLC_avg_dB=skyG;
for i=1:91
    El_Elec(i)=91-i;  %Electronic Elevation Steering
    AF20(:,:,i)=arrayFm(k_V,x20,y20,z20,phi,theta,Az_Elec,El_Elec(i)); %array factor calculation
    pat20(:,:,i)= AF20(:,:,i).*NewAntVHF_l;
    V20(:,:,i)=10*log10(pat20(:,:,i));
    
    MLS_data= MSL_extractor(V20(:,:,i),Az_Elec,El_Elec(i),Az,El,y20);
    SLhp_data = SLhalfpower(V20(:,:,i), Az, Az_Elec, El, El_Elec(i), y20);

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
    
    i=i+1
end

[SL_deg_ints,SL_amp_ints] = MLSLinter(ML_series,SL_series);
[SLm_deg_ints,SLm_amp_ints] = MLSLinter(ML_series,SLmax);
[SkyG_deg_ints,SkyG_amp_ints] = MLSLinter(ML_series,skyG);

figure(1)
plot(1:91, ML_series,'-','Color', 'r', 'LineWidth', 2)
hold on
plot(1:91, SL_series,'-','Color', 'b', 'LineWidth', 2)
plot(1:91, MLC_avg_dB,'-','Color', 'm', 'LineWidth', 2)
plot(1:91, SLmax, '-', 'Color', [0.5, 0, 0.5], 'LineWidth', 2) 
plot(1:91, Fmean, '-', 'Color', 'g', 'LineWidth', 2)
plot(1:91, Omegahp, '-', 'Color', 'c', 'LineWidth', 2)

xlabel('Elevation Steering Angle [\circ]', 'FontSize', 15)
ylabel('Amplitude', 'FontSize', 15)

ylim([-15 max(ML_series)+5])
xlim([1 90])

xticks([0 10 20 30 40 50 60 70 80 90])
xticklabels({'90', '80', '70', '60', '50', '40', '30', '20', '10', '0'})
legend({'ML [dBi]',...
    ['\langleSL(\phi)\rangle [dBi] | \cap: ',num2str(SL_deg_ints),'\circ, ',num2str(SL_amp_ints,3),' dBi | \Delta\theta=',num2str(2*(90-SL_deg_ints)),'\circ'],...
    ['\langleBP(\theta,\phi)\rangle [dBi] | \cap: ',num2str(SkyG_deg_ints),'\circ, ',num2str(SkyG_amp_ints,3),' dBi | \Delta\theta=',num2str(2*(90-SkyG_deg_ints)),'\circ'],...
    ['SL_{max} [dBi] | \cap: ',num2str(SLm_deg_ints),'\circ, ',num2str(SLm_amp_ints,3),' dBi | \Delta\theta=',num2str(2*(90-SLm_deg_ints)),'\circ'],...
    'BW_{HP} [\circ]', '\Omega_{SL>HP} [sr]'}, ...
    "Location", "southwest", "FontSize", 10)
grid on
hold off
save('Uni_Es_V.mat',"ML_series","SL_series","MLC_avg_dB","SLmax","Fmean","Omegahp")
%%
figure(2);

for angle = 1:90
    clf; % Clears the entire figure, preventing overlapping plots
    
    Vuhf = V20(:,:,angle);
    CBPslicePlotter(Vuhf, Az, El, dEl, 0, 'b'); 
    title(sprintf('\\theta Steering Angle = %d°', 91-angle));
    drawnow; % Force MATLAB to update the figure
    
    % % Capture the current figure as an image
    % frame = getframe(gcf);
    % im = frame2im(frame);           % Convert frame to image
    % [imind, cm] = rgb2ind(im, 256); % Convert image to indexed color

    % % Write to GIF file
    % if angle == 1
    %     imwrite(imind, cm, filename, 'gif', 'Loopcount', inf, 'DelayTime', 0.1);
    % else
    %     imwrite(imind, cm, filename, 'gif', 'WriteMode', 'append', 'DelayTime', 0.1);
    % end
end

% angle=30;
% Vuhf=V20(:,:,angle);
% MainLobeU=MainLobe20(angle,:);
% SideLobeU=SideLobe20(angle,:);
% bwU=bw20(angle,:);
% 
% 
% [maxbwU,maxindU]=max(bwU);
% AzindBWU=Az(maxindU);
% [maxslU,indiU]=max(SideLobeU);
% AzindSU=Az(indiU);
% [minslU,min_indiU]=min(SideLobeU);
% AzindSU_min=Az(min_indiU);
% skyGU=pi*pow2db(mean(mean(cosd(El)'.*db2pow(Vuhf))))/2;
% figure(2)
% plot(Az,SideLobeU)
% hold on
% plot(Az,MainLobeU,'r')
% % plot(AzindSU,maxslU,'r.','MarkerSize',12)
% % plot(AzindSU_min,minslU,'r.','MarkerSize',12)
% yline(mean(skyGU),'m')
% ylabel('Amplitude [dBi]','FontSize',15)
% ylim([min(MainLobeU)-5 max(MainLobeU)+5])
% xlim([min(Az) max(Az)])
% % title("Main/Side Lobe Angular Magnitude Electronic Beam Steering at \theta=60°",'FontSize',15)
% xlabel('Azimuthal Angle','FontSize',15)
% legend({'Side Lobe','Main Lobe','Sky Gain Average'},"Location","northeast","FontSize",15);
% grid
% hold off
% 
% % % 
% 
