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

SLmax=skyG;
FWHM=zeros(90,length(Az));
Fmean=skyG;

for i=1:91
    El_Elec(i)=91-i;  %Electronic Elevation Steering
    AF20(:,:,i)=arrayFm(k_U,x20,y20,z20,phi,theta,Az_Elec,El_Elec(i)); %array factor calculation
    pat20(:,:,i)= AF20(:,:,i).*NewAntUHF_l;
    V20(:,:,i)=10 * log10(pat20(:,:,i));
    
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
%%
figure(1)
plot(1:91,ML_series,'r','LineWidth',2)
hold on
plot(1:91,SL_series,'b','LineWidth',2)
plot(1:91,skyG,'m','LineWidth',2)
plot(1:91,SLmax,'LineWidth',2)
plot(1:91,Fmean,'LineWidth',2)
grid
xlim([1 90])
ylim([-10 max(Fmean)])

% title('Main Lobe and Side Lobe Electronic Steering Sweep','FontSize',15)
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
% %%
% figure(2)
% CBPslicePlotter(V20(:,:,60),Az,El,dEl,0,'b')


