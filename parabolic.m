clear; clear all.; clc;

% Constants
fUHF = 435e6; % Frequency in Hz
fVHF = 145e6; % Frequency in Hz
ant1=reflectorParabolic;
ant2=reflectorParabolic;
Az_Elec=0; %Electronic Azimuthal Steering
El_Elec=90;  %Electronic Elevation Steering
Az_Mech=0; %Mechanical Azimuthal Steering
El_Mech=90;  %Mechanical Elevation Steering
theta = linspace(-90, 90, 361); % Elevation angles from 0 to 180 degrees
phi = linspace(-180, 180, 361); % Azimuth angles from 0 to 360 degrees
dAz=1;
dEl=0.5;
Az=-180:dAz:180;
El=-90:dEl:90;

% Create a parabolic antenna element for UHF
antUHF = design(ant1, fUHF);
antVHF = design(ant2, fVHF);
% figure(1)
% pattern(antUHF, fUHF,Az,El);
% figure(2)
% pattern(antVHF, fVHF,Az,El);
% Calculate the beam pattern for UHF
Vuhf=pattern(antUHF, fUHF,Az,El);
Vvhf=pattern(antVHF, fVHF,Az,El);
Az_st_ind=find(Az==Az_Elec);


y=2;
MLS_dataU= MSL_extractor(Vuhf,Az_Elec,El_Elec,Az,El,y);
MainLobeU=MLS_dataU.MainLobe;
SideLobeU=MLS_dataU.SideLobe;
indUHF=MLS_dataU.ind;
FWHM_U=MLS_dataU.FWHM;
bwUHF=MLS_dataU.bw;
skyGU=MLS_dataU.skyG;
bwmeanU=mean(bwUHF);
SLmeanU=10*log10(mean(10.^(SideLobeU/10)));%UHF side lobe mean [dBi]
MLhpU = 10 * log10(10.^(mean(MainLobeU)/10) / 2);
[maxslU,indiU]=max(SideLobeU);
AzindSU=Az(indiU);
SLsolidU= SLhalfpower(Vuhf,Az,Az_Elec,El,El_Elec,y);
SLhpU=SLsolidU.SLhp_sum;
MLCU=SLsolidU.MLB_avg_dB;
OmegaSLU=sum(SLsolidU.Omega_sidelobe);



MLS_dataV = MSL_extractor(Vvhf,Az_Elec,El_Elec,Az,El,y);
SLsolidV= SLhalfpower(Vvhf,Az,Az_Elec,El,El_Elec,y);
SLhpV=SLsolidV.SLhp_sum;
MLCV=SLsolidV.MLB_avg_dB;
OmegaSLV=sum(SLsolidV.Omega_sidelobe);
MainLobeV=MLS_dataV.MainLobe;
SideLobeV=MLS_dataV.SideLobe;
indVHF=MLS_dataV.ind;
FWHM_V=MLS_dataV.FWHM;
bwVHF=MLS_dataV.bw;
skyGV=MLS_dataV.skyG;
bwmeanV=mean(bwVHF);
SLmeanV=10*log10(mean(10.^(SideLobeV/10)));%UHF side lobe mean [dBi]
MLhpV = 10 * log10(10.^(mean(MainLobeV)/10) / 2);
[maxslV,indiV]=max(SideLobeV);
AzindSV=Az(indiV);


%%
figure(3)
plot(Az,MainLobeU,'r');
hold on
yline(MLhpU, '-.r');
plot(Az,SideLobeU,'b');
plot(AzindSU,maxslU,'r.','MarkerSize',12);
yline(SLmeanU);
yline(MLCU,"m")
ylabel('Magnitude [dBi]');
ylim([-25 40]);
xlim([min(Az) max(Az)]);
xlabel('Azimuthal Angle');
% title('Side/Main Lobe Angular Magnitude')
legend({['ML: ', num2str(max(MainLobeU), 3), ' dBi | BW_{HP}: ', num2str(mean(FWHM_U), 3), '\circ |  N_{SL>HP}: ',num2str(SLhpU),' peaks'],...
        ['ML_{HP}: ', num2str((MLhpU), 3), ' dBi | \Omega_{SL>HP}:',num2str(OmegaSLU,4),' sr'],...
        ['SL_{peak}(\phi) | \langle\Delta\theta_{SL}\rangle: ', num2str(bwmeanU, 3), '\circ'],...
        ['SL_{max}: ', num2str(maxslU, 3), ' dBi', ' | A_{dBi}: ', num2str(max(MainLobeU) - maxslU, 3), ' dBi'],... 
        ['\langleSL\rangle: ', num2str(SLmeanU, 3), ' dBi', ' | A_{dBi}: ', num2str(max(MainLobeU) - SLmeanU, 3), ' dBi'],...
        ['MLC ratio: ', num2str(mean(MLCU), 3), ' dBi']}, 'FontSize', 10,...
        'NumColumns',2);
grid;
hold off;

figure(4)
plot(Az,MainLobeV,'r');
hold on
yline(MLhpV, '-.r');
plot(Az,SideLobeV,'b');
plot(AzindSV,maxslV,'r.','MarkerSize',12);
% plot(AzindSV_min,minslV,'r.','MarkerSize',12);
yline(SLmeanV);
yline(MLCV,'m');
ylabel('Magnitude [dBi]');
ylim([-25 40]);
xlim([min(Az) max(Az)]);
xlabel('Azimuthal Angle');
% title('Side/Main Lobe Angular Magnitude')
legend({['ML: ', num2str(max(MainLobeV), 3), ' dBi | BW_{HP}: ', num2str(mean(FWHM_V), 3), '\circ |  N_{SL>HP}: ',num2str(SLhpV),' peaks'],...
        ['ML_{HP}: ', num2str((MLhpV), 3), ' dBi | \Omega_{SL>HP}:',num2str(OmegaSLV,4),' sr'],...
        ['SL_{peak}(\phi) | \langle\Delta\theta_{SL}\rangle: ', num2str(bwmeanV, 3), '\circ'],...
        ['SL_{max}: ', num2str(maxslV, 3), ' dBi', ' | A_{dBi}: ', num2str(max(MainLobeV) - maxslV, 3), ' dBi'],... 
        ['\langleSL\rangle: ', num2str(SLmeanV, 3), ' dBi', ' | A_{dBi}: ', num2str(max(MainLobeV) - SLmeanV, 3), ' dBi'],...
        ['MLC ratio: ', num2str(mean(MLCV), 3), ' dBi']}, 'FontSize', 10,...
        'NumColumns',2);
grid;
hold off;

%%
figure(5)
CBPslicePlotter(Vuhf,Az,El,dEl,0,'b')

figure(6)
CBPslicePlotter(Vvhf,Az,El,dEl,0,'b')




