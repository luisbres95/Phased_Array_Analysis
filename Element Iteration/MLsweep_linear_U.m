% Main Lobe and SideLobe Iteration - Linear Array Version
clear; clear all.; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'

% General Parameters
minDist = 3;
Az_Elec = 0; % Electronic Azimuthal Steering
El_Elec = 90; % Electronic Elevation Steering
Az_Mech = 0; % Mechanical Azimuthal Steering
El_Mech = 90; % Mechanical Elevation Steering
theta = linspace(-90, 90, 361);
phi = linspace(-180, 180, 361);
dAz = 1;
dEl = 0.5;
Az = -180:dAz:180;
El = -90:dEl:90;
fcUHF = 435e6;
c = physconst('LightSpeed');
k_U = 2 * pi * fcUHF / c;
load Ant_UHF.mat AntUHF

ax = rotz(Az_Mech) * roty(90 - El_Mech);
NewAntUHF = rotpat(AntUHF, Az, El, ax);
NewAntUHF_l = 10.^(NewAntUHF / 10);

% Iteration Parameters
N_values = [1, 4, 6, 8, 10, 12, 14, 16, 18, 20];
spacing = 3; % Fixed spacing for linear array

ML_series = [];
SL_series = [];
sky_series = [];
SLmax_series = [];
F_series = [];
SLhp_series = [];
Omehahp_series = [];

for trial = 1:length(N_values)
    N = N_values(trial);
    
    % Generate linear array coordinates
    if N == 1
        x = 0; y = 0; z = 0;
    else
        x = (0:1:N-1) * spacing;
        y = zeros(1, length(x));
        z = y;
    end
    
    % Calculate array pattern
    AF = arrayFm(k_U, x, y, z, phi, theta, Az_Elec, El_Elec);
    patt = AF .* NewAntUHF_l;
    V = 10 * log10(patt);
    
    % Special handling for 1-element case
    if N == 1
        El_ind_rot = find(El == El_Elec);
        ML = V(El_ind_rot, 90);
        SL = mean(min(V));
        SLmax = mean(min(V));
        F = 75;
        
        % Calculate sky gain average for northern hemisphere (0-90° elevation)
        northern_hemisphere_indices = find(El >= 0 & El <= 90);
        Vbp_northern = V(northern_hemisphere_indices, :);
        Vbp_N_lin = 10.^(Vbp_northern/10);
        El_rad = deg2rad(El(northern_hemisphere_indices));
        cos_weight = 1; % No cosine weighting
        weighted_Vbp = Vbp_N_lin .* cos_weight(:);
        average_Vbp = mean(weighted_Vbp(:));
        sky = 10*log10(pi*average_Vbp/2);
        
        % SLHP calculations for 1-element
        SLhp_data = SLHP(V, Az, Az_Elec, El, El_Elec, 0);
        SLhp = SLhp_data.SLhp_sum;
        Omegahp = SLhp_data.Omega_sidelobe;
    else
        % Extract pattern metrics for arrays with N > 1
        MLS_data = MSL_extractor(V, Az_Elec, El_Elec, Az, El, y);
        SLhp_data = SLhalfpower(V, Az, Az_Elec, El, El_Elec, y);

        ML = mean(MLS_data.MainLobe);
        SL = 10*log10(mean(10.^(MLS_data.SideLobe/10)));
        SLmax = max(MLS_data.SideLobe);
        F = mean(MLS_data.FWHM);
        sky = SLhp_data.MLC_avg_dB;
        
        SLhp = SLhp_data.SLhp_sum;
        Omegahp = SLhp_data.Omega_sidelobe;
    end
    
    % Store results
    ML_series = [ML_series, ML];
    SL_series = [SL_series, SL];
    sky_series = [sky_series, sky];
    SLmax_series = [SLmax_series, SLmax];
    F_series = [F_series, F];
    SLhp_series = [SLhp_series, SLhp];
    Omehahp_series = [Omehahp_series, Omegahp];

    fprintf('Trial %d:\nNumber of elements: %d\nElement spacing: %.2f\n', trial, N, spacing);
end

% Plot results
figure(1)
plot(1:length(N_values), ML_series, 'r', 'LineWidth', 2)
hold on
plot(1:length(N_values), SL_series, 'b', 'LineWidth', 2)
plot(1:length(N_values), sky_series, 'm', 'LineWidth', 2)
plot(1:length(N_values), SLmax_series, 'LineWidth', 2)
plot(1:length(N_values), F_series, 'LineWidth', 2)
plot(1:length(N_values), SLhp_series, 'LineWidth', 2)
plot(1:length(N_values), Omehahp_series, 'LineWidth', 2)
grid
xlabel('Number of Elements of Array', 'FontSize', 15)
ylabel('Amplitude', 'FontSize', 15)
ylim([-5 max(F_series)+5])
legend({'ML [dBi]', '\langleSL(\phi)\rangle [dBi]', '\langleBP(\theta,\phi)\rangle [dBi]',...
    'SL_{max} [dBi]', 'BW_{HP} [\circ]', 'N_{SL>HP} [peaks]', '\Omega_{SL>HP} [sr]'},...
    "Location", "northeast", "FontSize", 10, "NumColumns", 2);
xticks(1:length(N_values));
xticklabels(arrayfun(@num2str, N_values, 'UniformOutput', false));
hold off

save('Data_Linear_U.mat',"ML_series","SL_series","sky_series","SLmax_series","F_series","SLhp_series",...
    "Omehahp_series")




% %Main Lobe and SideLobe Iteration
% clear; clear all.; clc;
% %General Parameters
% % minDist=4.42;
% minDist=3;
% Az_Elec=0; %Electronic Azimuthal Steering
% El_Elec=90;  %Electronic Elevation Steering
% Az_Mech=0; %Mechanical Azimuthal Steering
% El_Mech=90;  %Mechanical Elevation Steering
% theta = linspace(-90, 90, 361); % Elevation angles from 0 to 180 degrees
% phi = linspace(-180, 180, 361); % Azimuth angles from 0 to 360 degrees
% dAz=1;
% dEl=0.5;
% Az=-180:dAz:180;
% El=-90:dEl:90;
% fcUHF=435e6;
% c = physconst ('LightSpeed');
% k_U=2*pi*fcUHF/c;
% load Ant_UHF.mat AntUHF
% 
% ax = rotz(Az_Mech)*roty(90-El_Mech);
% NewAntUHF = rotpat(AntUHF,Az,El,ax);
% Az_st_ind=find(Az==Az_Elec);
% NewAntUHF_l = 10.^(NewAntUHF/10);
% 
% %Array Configurations
% %Array Factor and properties for 1 element array
% x1=0;
% y1=0;
% z1=0;
% AF1=arrayFm(k_U,x1,y1,z1,phi,theta,Az_Elec,El_Elec); %array factor calculation
% patt1 = AF1.*NewAntUHF_l;
% V1 = 10 * log10(patt1);
% [MainLobe1,SideLobe1,ind1,bw1,~,sky1] = MSL_extractor(V1,Az_Elec,El_Elec,Az,El,y1);
% ML1=mean(MainLobe1);
% SL1=mean(SideLobe1);
% SLmax1=max(SideLobe1);
% El_ind_rot=find(El==El_Elec);
% El_Elec1=10;
% F1=FWHM_calc(V1,El_ind_rot,El_Elec1,Az,El);
% 
% 
% %4 Element Array
% N4=4-1;
% x4=(0:1:N4)*3;
% y4=zeros(1,length(x4));
% z4=y4;
% %Array Factor and properties for 4 element array
% AF4=arrayFm(k_U,x4,y4,z4,phi,theta,Az_Elec,El_Elec); %array factor calculation
% patt4 = AF4.*NewAntUHF_l;
% V4 = 10 * log10(patt4);
% [MainLobe4,SideLobe4,ind4,bw4,F4,sky4] = MSL_extractor(V4,Az_Elec,El_Elec,Az,El,y4);
% ML4=mean(MainLobe4);
% SL4=mean(SideLobe4);
% SLmax4=max(SideLobe4);
% F4=mean(F4);
% 
% %6 Element Array
% N6=6-1;
% x6=(0:1:N6)*3;
% y6=zeros(1,length(x6));
% z6=y6;
% %Array Factor and properties for 6 element array
% AF6=arrayFm(k_U,x6,y6,z6,phi,theta,Az_Elec,El_Elec); %array factor calculation
% patt6 = AF6.*NewAntUHF_l;
% V6 = 10 * log10(patt6);
% [MainLobe6,SideLobe6,ind6,bw6,F6,sky6] = MSL_extractor(V6,Az_Elec,El_Elec,Az,El,y6);
% ML6=mean(MainLobe6);
% SL6=mean(SideLobe6);
% SLmax6=max(SideLobe6);
% F6=mean(F6);
% 
% 
% %8 Element Array
% N8=8-1;
% x8=(0:1:N8)*3;
% y8=zeros(1,length(x8));
% z8=y8;
% %Array Factor and properties for 8 element array
% AF8=arrayFm(k_U,x8,y8,z8,phi,theta,Az_Elec,El_Elec); %array factor calculation
% patt8 = AF8.*NewAntUHF_l;
% V8 = 10 * log10(patt8);
% [MainLobe8,SideLobe8,ind8,bw8,F8,sky8] = MSL_extractor(V8,Az_Elec,El_Elec,Az,El,y8);
% ML8=mean(MainLobe8);
% SL8=mean(SideLobe8);
% SLmax8=max(SideLobe8);
% F8=mean(F8);
% 
% 
% %10 Element Array
% N10=10-1;
% x10=(0:1:N10)*3;
% y10=zeros(1,length(x10));
% z10=y10;
% %Array Factor and properties for 10 element array
% AF10=arrayFm(k_U,x10,y10,z10,phi,theta,Az_Elec,El_Elec); %array factor calculation
% patt10 = AF10.*NewAntUHF_l;
% V10 = 10 * log10(patt10);
% [MainLobe10,SideLobe10,ind10,bw10,F10,sky10] = MSL_extractor(V10,Az_Elec,El_Elec,Az,El,y10);
% ML10=mean(MainLobe10);
% SL10=mean(SideLobe10);
% SLmax10=max(SideLobe10);
% F10=mean(F10);
% 
% %12 Element Array
% N12=12-1;
% x12=(0:1:N12)*3;
% y12=zeros(1,length(x12));
% z12=y12;
% %Array Factor and properties for 12 element array
% AF12=arrayFm(k_U,x12,y12,z12,phi,theta,Az_Elec,El_Elec); %array factor calculation
% patt12 = AF12.*NewAntUHF_l;
% V12 = 10 * log10(patt12);
% [MainLobe12,SideLobe12,ind12,bw12,F12,sky12] = MSL_extractor(V12,Az_Elec,El_Elec,Az,El,y12);
% ML12=mean(MainLobe12);
% SL12=mean(SideLobe12);
% SLmax12=max(SideLobe12);
% F12=mean(F12);
% 
% %14 Element Array
% N14=14-1;
% x14=(0:1:N14)*3;
% y14=zeros(1,length(x14));
% z14=y14;
% %Array Factor and properties for 14 element array
% AF14=arrayFm(k_U,x14,y14,z14,phi,theta,Az_Elec,El_Elec); %array factor calculation
% patt14 = AF14.*NewAntUHF_l;
% V14 = 10 * log10(patt14);
% [MainLobe14,SideLobe14,ind14,bw14,F14,sky14] = MSL_extractor(V14,Az_Elec,El_Elec,Az,El,y14);
% ML14=mean(MainLobe14);
% SL14=mean(SideLobe14);
% SLmax14=max(SideLobe14);
% F14=mean(F14);
% 
% %16 Element Array
% N16=16-1;
% x16=(0:1:N16)*3;
% y16=zeros(1,length(x16));
% z16=y16;
% %Array Factor and properties for 16 element array
% AF16=arrayFm(k_U,x16,y16,z16,phi,theta,Az_Elec,El_Elec); %array factor calculation
% patt16 = AF16.*NewAntUHF_l;
% V16 = 10 * log10(patt16);
% [MainLobe16,SideLobe16,ind16,bw16,F16,sky16] = MSL_extractor(V16,Az_Elec,El_Elec,Az,El,y16);
% ML16=mean(MainLobe16);
% SL16=mean(SideLobe16);
% SLmax16=max(SideLobe16);
% F16=mean(F16);
% 
% %18 Element Array
% N18=18-1;
% x18=(0:1:N18)*3;
% y18=zeros(1,length(x18));
% z18=y18;
% %Array Factor and properties for 18 element array
% AF18=arrayFm(k_U,x18,y18,z18,phi,theta,Az_Elec,El_Elec); %array factor calculation
% patt18 = AF18.*NewAntUHF_l;
% V18 = 10 * log10(patt18);
% [MainLobe18,SideLobe18,ind18,bw18,F18,sky18] = MSL_extractor(V18,Az_Elec,El_Elec,Az,El,y18);
% ML18=mean(MainLobe18);
% SL18=mean(SideLobe18);
% SLmax18=max(SideLobe18);
% F18=mean(F18);
% 
% %20 Element Array
% N20=20-1;
% x20=(0:1:N20)*3;
% y20=zeros(1,length(x20));
% z20=y20;
% %Array Factor and properties for 20 element array
% AF20=arrayFm(k_U,x20,y20,z20,phi,theta,Az_Elec,El_Elec); %array factor calculation
% patt20 = AF20.*NewAntUHF_l;
% V20 = 10 * log10(patt20);
% [MainLobe20,SideLobe20,ind20,bw20,F20,sky20] = MSL_extractor(V20,Az_Elec,El_Elec,Az,El,y20);
% ML20=mean(MainLobe20);
% SL20=mean(SideLobe20);
% SLmax20=max(SideLobe20);
% F20=mean(F20);
% 
% ML_series=[ML1,ML4,ML6,ML8,ML10,ML12,ML14,ML16,ML18,ML20];
% SL_series=[SL1,SL4,SL6,SL8,SL10,SL12,SL14,SL16,SL18,SL20];
% sky_series=[sky1,sky4,sky6,sky8,sky10,sky12,sky14,sky16,sky18,sky20];
% SLmax_series=[SLmax1,SLmax4,SLmax6,SLmax8,SLmax10,SLmax12,SLmax14,SLmax16,SLmax18,SLmax20];
% F_series=[F1,F4,F6,F8,F10,F12,F14,F16,F18,F20];
% figure(1)
% plot(1:10,ML_series,'r','LineWidth',2)
% hold on
% plot(1:10,SL_series,'b','LineWidth',2)
% plot(1:10,sky_series,'m','LineWidth',2)
% plot(1:10,SLmax_series,'LineWidth',2)
% plot(1:10,F_series,'LineWidth',2)
% grid
% xlabel('Number of Elements of Array','FontSize',15)
% ylabel('Amplitude','FontSize',15)
% % title('Main Lobe and Side Lobe Element Iteration','FontSize',15)
% legend({'Main Lobe [dBi]','Side Lobe Magnitude [dBi]','Sky Gain Average [dBi]',...
%     'Side Lobe max [dBi]','FWHM [\circ]'},"Location","northeast","FontSize",10);
% xticks([1 2 3 4 5 6 7 8 9 10]);
% xticklabels({'1','4','6','8','10','12','14','16','18','20'})
% hold off
% % 
% % Vuhf=V20;
% % MainLobeU=MainLobe20;
% % SideLobeU=SideLobe20;
% % bwU=bw20;
% % patternU=pat20;
% % [V_phithetaU,phiU,thetaU] = azel2phithetapat(Vuhf,Az,El);
% % [maxbwU,maxindU]=max(bwU);
% % AzindBWU=Az(maxindU);
% % [maxslU,indiU]=max(SideLobeU);
% % AzindSU=Az(indiU);
% % [minslU,min_indiU]=min(SideLobeU);
% % AzindSU_min=Az(min_indiU);
% % skyGU=pi*pow2db(mean(mean(cosd(El)'.*db2pow(Vuhf))))/2;
% % figure(2)
% % hold on
% % plot(Az,SideLobeU);
% % plot(Az,MainLobeU,'r');
% % plot(AzindSU,maxslU,'r.','MarkerSize',12)
% % plot(AzindSU_min,minslU,'r.','MarkerSize',12)
% % % plot(Az,BackLobeU,'g');
% % % plot(Az,MainLobeU-BackLobeU,'b');
% % plot(Az,MainLobeU-skyGU)
% % plot(Az,MainLobeU-SideLobeU,'m')
% % ylabel('Magnitude [dB]')
% % ylim([0 (max(MainLobeU)+10)])
% % xlim([min(Az) max(Az)])
% % title('UHF Full Az Scan of Elevation Cut Side Lobe Level')
% % xlabel('Azimuthal Angle')
% % legend({['Side Lobe Level | Spread: ',num2str((maxslU-minslU),3),' dBi'],...
% %     ['Main Lobe Level: ',num2str(max(MainLobeU),3),' dBi = ',num2str(db2pow(max(MainLobeU)),3),' W'],...
% %     ['Max SL: ',num2str(maxslU,3),' dBi at: ',num2str(AzindSU),'°',' with BW: ',num2str(bwU(indiU)),'°'],...
% %     ['Min SL: ',num2str(minslU,3),' dBi at: ',num2str(AzindSU_min),'°',' with BW: ',num2str(bwU(min_indiU)),'°'],... 
% %     ['Main Lobe/Sky Gain Average Ratio: ',num2str(mean(MainLobeU-skyGU),3),' dBi'],...
% %     'Main Lobe/Side Lobe Ratio'},'NumColumns',2,'FontSize',9)
% % grid
% % hold off
% % % ['Back Lobe Level: ',num2str(max(BackLobeU),3),' dBi = ',num2str(db2pow(max(BackLobeU)),3),' W'],...
% % % ['Front to Back Ratio: ',num2str(max(MainLobeU-BackLobeU),3),' dBi'],...
% 
% % figure(4)
% % [Phi, Theta] = meshgrid(phi, theta);
% % beam_pattern_dBU=(BeamNorm(NewAntUHF,patternU));
% % xU=beam_pattern_dBU.*cosd(Theta).*cosd(Phi);
% % yU=beam_pattern_dBU.*cosd(Theta).*sind(Phi);
% % zU=beam_pattern_dBU.*sind(Theta);
% % surf(xU, yU, zU,'EdgeColor','flat');
% % xlabel('X');
% % ylabel('Y');
% % zlabel('Z');
% % colormap 'turbo'
% % title('UHF')
% % view(0,0)