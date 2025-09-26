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

%Random+Fixed Array
NF20 = 10;
NR20=10;
r20=14;
mdF=3;%Minimum distance 
[x20,y20,z20] = randFixcoord(NF20,mdF,NR20,r20);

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

SLmax=skyG;
FWHM=zeros(90,length(Az));
Fmean=skyG;

for i=1:91
    El_Elec(i)=91-i;  %Electronic Elevation Steering
    AF20(:,:,i)=arrayFm(k_V,x20,y20,z20,phi,theta,Az_Elec,El_Elec(i)); %array factor calculation
    pat20(:,:,i)= AF20(:,:,i).*NewAntVHF_l;
    V20(:,:,i)=10*log10(pat20(:,:,i));
    [MainLobe20(i,:),SideLobe20(i,:),ind20(i,:),bw20(i,:),FWHM(i,:),skyG(i)] = MSL_extractor(V20(:,:,i),Az_Elec,El_Elec(i),Az,El,y20);
    ML_series(i)=MainLobe20(i,Az_st_ind);
    SL_series(i)=mean(SideLobe20(i,:));
    
    SLmax(i)=max(SideLobe20(i,:));
    Fmean(i)=mean(FWHM(i,:));
    
    i=i+1
end

[SL_deg_ints,SL_amp_ints] = MLSLinter(ML_series,SL_series);
[SLm_deg_ints,SLm_amp_ints] = MLSLinter(ML_series,SLmax);
[SkyG_deg_ints,SkyG_amp_ints] = MLSLinter(ML_series,skyG);
figure(1)
plot(1:91,ML_series,'r','LineWidth',2)
hold on
plot(1:91,SL_series,'b','LineWidth',2)
plot(1:91,skyG,'m','LineWidth',2)
plot(1:91,SLmax,'LineWidth',2)
plot(1:91,Fmean,'LineWidth',2)
grid
xlim([1 90])
ylim([-7 25])
xlabel('Elevation Steering Angle [\circ]','FontSize',15)
ylabel('Amplitude','FontSize',15)
legend({'Main Lobe [dBi]',...
    ['SL mean [dBi] | \cap: ',num2str(SL_deg_ints),'\circ, ',num2str(SL_amp_ints,3),' dBi | \Delta\theta=',num2str(2*(90-SL_deg_ints)),'\circ'],...
    ['BP Mean [dBi] | \cap: ',num2str(SkyG_deg_ints),'\circ, ',num2str(SkyG_amp_ints,3),' dBi | \Delta\theta=',num2str(2*(90-SkyG_deg_ints)),'\circ'],...
    ['SL max [dBi] | \cap: ',num2str(SLm_deg_ints),'\circ, ',num2str(SLm_amp_ints,3),' dBi | \Delta\theta=',num2str(2*(90-SLm_deg_ints)),'\circ']...
    ,'FWHM [\circ]'},"Location","southwest","FontSize",10);
xticks([0 10 20 30 40 50 60 70 80 90])
xticklabels({'90','80','70','60','50','40','30','20','10','0'})
hold off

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
% % Define the azimuthal angle you want to plot (in degrees)
% desiredAzimuth = Az_Elec;  % Change this to the desired azimuth angle
% AzUC1=Az_Elec;
% % Find the index of the desired azimuth angle in the 'Az' array
% ang1U = find(Az == desiredAzimuth);
% 
% % Extract the elevation cut beam pattern for the specified azimuth angle
% elevationCutPattern = Vuhf(:, ang1U);
% 
% % Determine the index for the azimuthal angle that is 180 degrees away
% PhiThetaU1 = azel2phitheta([AzUC1;10],false);
% PhiUC1=PhiThetaU1(1,1)+180;
% if PhiUC1>360    
%     azelU1= phitheta2azel([PhiUC1-360;0],false);
% else 
%    azelU1= phitheta2azel([PhiUC1;0],false);
% end
% AzUC2=azelU1(1,1);
% ang2U=find(Az==(AzUC2));
% 
% 
% % Extract the elevation cut beam pattern for the azimuth 180 degrees away
% elevationCutPattern2 = Vuhf(:, ang2U);
% 
% % Create a full set of elevation angles to cover the entire vertical slice
% fullEl = deg2rad(El);
% 
% 
% 
% % Create a polar plot for the full vertical slice
% figure(3)
% 
% polarplot((fullEl), elevationCutPattern, 'b', 'LineWidth', 1);
% 
% hold on
% theta_2U=-deg2rad(90:dEl:270);
% polarplot(theta_2U,elevationCutPattern2 , 'b', 'LineWidth', 1);
% 
% % Customize the polar plot
% % title(['Full Elevation Cut Beam Pattern at Azimuth = ' num2str(desiredAzimuth) ' degrees']);
% min_tU=[min(Vuhf(:,ang1U)) min(Vuhf(:,ang1U))];
% max_tU=[max(Vuhf(:,ang1U)) max(Vuhf(:,ang1U))];
% rlim([min(min_tU) (max(max_tU))])
% ax1 = gca;
% ax1.ThetaZeroLocation = 'right';  % Adjust the 0 degrees to be at the right
% hold off
% 
