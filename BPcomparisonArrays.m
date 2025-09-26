%General code for beam pattern analysis
%Copyright 2024 Luis Mario Bres Castro

%This code computes the following results for UHF/VHF phased array
%antennas:
%-Side Lobe Angular Magnitude (SL values of elevation cut beam pattern
%across azimuth domain.
%-Side Lobe angular beam width across azimuth domain
%-Beam pattern elevation cut slice


clear; clear all.; clc;

%General Parameters
Az_Elec=0; %Electronic Azimuthal Steering Angle
El_Elec=90;  %Electronic Elevation Steering Angle
Az_Mech=0; %Mechanical Azimuthal Steering Angle
El_Mech=90;  %Mechanical Elevation Steering Angle
theta = linspace(-90, 90, 361); % Elevation angles 
phi = linspace(-180, 180, 361); % Azimuth angles 
dAz=1; %azimuith array step
dEl=0.5; %elevation array step
Az=-180:dAz:180; %azimuth array
El=-90:dEl:90; %elevation array
fcUHF=435e6;%UHF resonant frequency
fcVHF=145e6;%VHF resonant frequency
c = physconst ('LightSpeed');%speed of light
k_U=2*pi*fcUHF/c;%UHF wave number
k_V=2*pi*fcVHF/c;%VHF wave number
load Ant_UHF.mat AntUHF  %yagi-UHF single antenna beam pattern
load Ant_VHF.mat AntVHF  %yagi-VHF single antenna beam pattern


ax = rotz(Az_Mech)*roty(90-El_Mech); %axis parameter for rotation
NewAntUHF = rotpat(AntUHF,Az,El,ax); %new rotated beam pattern
NewAntUHF_l = 10.^(NewAntUHF/10);%rotated beam pattern in linear scale

NewAntVHF=rotpat(AntVHF,Az,El,ax); %axis parameter for rotation
NewAntVHF_l = 10.^(NewAntVHF/10); %new rotated beam pattern
Az_st_ind=find(Az==Az_Elec); %rotated beam pattern in linear scale

%Array distributions



%Uniform Array
Coord_uni=load("Coord_uni.mat");
xuni=Coord_uni.xuni;
yuni=Coord_uni.yuni;
zuni=Coord_uni.zuni;

%Main/Side Lobe Angular Magnitude for UHF uniform array
AF_Uuni=arrayFm(k_U,xuni,yuni,zuni,phi,theta,Az_Elec,El_Elec); %UHF array factor calculation
%%
figure(1)
MLS_uniU = MLSplotter(AF_Uuni,NewAntUHF_l,yuni,Az_Elec,El_Elec,'YES');
ylim([-3 35])
%%
Vuhfuni=MLS_uniU.Vbp;
MLUuni=MLS_uniU.MainLobe;
SLUuni=MLS_uniU.SideLobe;
SLmaxUuni=MLS_uniU.maxsl;
SLmeanUuni=MLS_uniU.SLmean;
FWHM_Uuni=MLS_uniU.FWHM;
skyGUuni=MLS_uniU.skyG;
bwMnUuni=MLS_uniU.bwmean;
AzUuni=MLS_uniU.AzindS;
SLhpUuni=MLS_uniU.SLhp;
OmegaUuni=MLS_uniU.OmegaSL;

%Main/Side Lobe Angular Magnitude for VHF uniform array
AF_Vuni=arrayFm(k_V,xuni,yuni,zuni,phi,theta,Az_Elec,El_Elec); %VHF array factor calculation
%%
figure(2)
MLS_uniV = MLSplotter(AF_Vuni,NewAntVHF_l,yuni,Az_Elec,El_Elec,'YES');
ylim([-3 35])
%%
Vvhfuni=MLS_uniV.Vbp;
MLVuni=MLS_uniV.MainLobe;
SLVuni=MLS_uniV.SideLobe;
SLmaxVuni=MLS_uniV.maxsl;
SLmeanVuni=MLS_uniV.SLmean;
FWHM_Vuni=MLS_uniV.FWHM;
skyGVuni=MLS_uniV.skyG;
bwMnVuni=MLS_uniV.bwmean;
AzVuni=MLS_uniV.AzindS;
SLhpVuni=MLS_uniV.SLhp;
OmegaVuni=MLS_uniV.OmegaSL;

% figure('Name', 'Uniform UHF/VHF');
% LeoPackPlotter(MLUuni,SLUuni,SLmaxUuni,SLmeanUuni,FWHM_Uuni,skyGUuni,bwMnUuni,AzUuni,SLhpUuni,OmegaUuni,...
%     MLVuni,SLVuni,SLmaxVuni,SLmeanVuni,FWHM_Vuni,skyGVuni,bwMnVuni,AzVuni,SLhpVuni,OmegaVuni)


% figure('Name', 'Uniform slice UHF');
% CBPslicePlotter(Vuhfuni,Az,El,dEl,0,'b')

% figure('Name', 'Uniform slice VHF');
% CBPslicePlotter(Vvhfuni,Az,El,dEl,0,'b')

%%
%Linear Array
% xlin=(0:1:19)*3;
% ylin=zeros(1,length(xlin));
% zlin=ylin;
Coord_lin=load("Coord_lin.mat");
xlin=Coord_lin.xlin;
ylin=Coord_lin.ylin;
zlin=Coord_lin.zlin;
%Main/Side Lobe Angular Magnitude for UHF linear array
AF_Ulin=arrayFm(k_U,xlin,ylin,zlin,phi,theta,Az_Elec,El_Elec); %UHF array factor calculation
%%
figure(3)
MLS_linU= MLSplotter(AF_Ulin,NewAntUHF_l,ylin,Az_Elec,El_Elec,'YES');
ylim([0 35])
%%
Vuhflin=MLS_linU.Vbp;
MLUlin=MLS_linU.MainLobe;
SLUlin=MLS_linU.SideLobe;
SLmaxUlin=MLS_linU.maxsl;
SLmeanUlin=MLS_linU.SLmean;
FWHM_Ulin=MLS_linU.FWHM;
skyGUlin=MLS_linU.skyG;
bwMnUlin=MLS_linU.bwmean;
AzUlin=MLS_linU.AzindS;
SLhpUlin=MLS_linU.SLhp;
OmegaUlin=MLS_linU.OmegaSL;

%Main/Side Lobe Angular Magnitude for VHF uniform array
AF_Vlin=arrayFm(k_V,xlin,ylin,zlin,phi,theta,Az_Elec,El_Elec); %VHF array factor calculation
%%
figure(4)
MLS_linV = MLSplotter(AF_Vlin,NewAntVHF_l,ylin,Az_Elec,El_Elec,'YES');
ylim([0 35])
%%
Vvhflin=MLS_linV.Vbp;
MLVlin=MLS_linV.MainLobe;
SLVlin=MLS_linV.SideLobe;
SLmaxVlin=MLS_linV.maxsl;
SLmeanVlin=MLS_linV.SLmean;
FWHM_Vlin=MLS_linV.FWHM;
skyGVlin=MLS_linV.skyG;
bwMnVlin=MLS_linV.bwmean;
AzVlin=MLS_linV.AzindS;
SLhpVlin=MLS_linV.SLhp;
OmegaVlin=MLS_linV.OmegaSL;
% figure('Name', 'Lineaer slice UHF');
% CBPslicePlotter(Vuhflin,Az,El,dEl,0,'b')
% figure('Name', 'Linear slice VHF');
% CBPslicePlotter(Vvhflin,Az,El,dEl,0,'b')
% figure('Name', 'Linear UHF/VHF');
% LeoPackPlotter(
% MLUlin,SLUlin,SLmaxUlin,SLmeanUlin,FWHM_Ulin,skyGUlin,bwMnUlin,AzUlin,SLhpUlin,OmegaUlin,...
%     MLVlin,SLVlin,SLmaxVlin,SLmeanVlin,FWHM_Vlin,skyGVlin,bwMnVlin,AzVlin,SLhpVlin,OmegaVlin)


%Crossed linear Array
% Define separation distance
% d_sep = 3; % Change as needed
% % Number of elements per line
% num_elements =5; % Half of 20 to make a cross
% [xclin,yclin,zclin]=CrossLinearCoords(num_elements,d_sep);
Coord_clin=load("Coord_clin.mat");
xclin=Coord_clin.xclin;
yclin=Coord_clin.yclin;
zclin=Coord_clin.zclin;


%Main/Side Lobe Angular Magnitude for UHF crossed linear array
AF_Urf=arrayFm(k_U,xclin,yclin,zclin,phi,theta,Az_Elec,El_Elec); %UHF array factor calculation
%%
figure(5)
MLS_clinU= MLSplotter(AF_Urf,NewAntUHF_l,yclin,Az_Elec,El_Elec,'YES');
ylim([6 30])
%%
Vuhfclin=MLS_clinU.Vbp;
MLUclin=MLS_clinU.MainLobe;
SLUclin=MLS_clinU.SideLobe;
SLmaxUclin=MLS_clinU.maxsl;
SLmeanUclin=MLS_clinU.SLmean;
FWHM_Uclin=MLS_clinU.FWHM;
skyGUclin=MLS_clinU.skyG;
bwMnUclin=MLS_clinU.bwmean;
AzUclin=MLS_clinU.AzindS;
SLhpUclin=MLS_clinU.SLhp;
OmegaUclin=MLS_clinU.OmegaSL;
% figure('Name', 'Cross-Linear slice UHF');
% CBPslicePlotter(Vuhfrf,Az,El,dEl,0,'b')
%Main/Side Lobe Angular Magnitude for VHF uniform array
AF_Vrf=arrayFm(k_V,xclin,yclin,zclin,phi,theta,Az_Elec,El_Elec); %VHF array factor calculation
%%
figure(6)
MLS_clinV= MLSplotter(AF_Vrf,NewAntVHF_l,yclin,Az_Elec,El_Elec,'YES');
ylim([6 30])
%%
Vvhfclin=MLS_clinV.Vbp;
MLVclin=MLS_clinV.MainLobe;
SLVclin=MLS_clinV.SideLobe;
SLmaxVclin=MLS_clinV.maxsl;
SLmeanVclin=MLS_clinV.SLmean;
FWHM_Vclin=MLS_clinV.FWHM;
skyGVclin=MLS_clinV.skyG;
bwMnVclin=MLS_clinV.bwmean;
AzVclin=MLS_clinV.AzindS;
SLhpVclin=MLS_clinV.SLhp;
OmegaVclin=MLS_clinV.OmegaSL;
% figure('Name', 'Cross-Linear slice VHF');
% CBPslicePlotter(Vvhfrf,Az,El,dEl,0,'b')
% figure('Name', 'Cross-linear UHF/VHF');
% LeoPackPlotter(MLUclin,SLUclin,SLmaxUclin,SLmeanUclin,FWHM_Uclin,skyGUclin,bwMnUclin,AzUclin,SLhpUclin,OmegaUclin,...
%     MLVclin,SLVclin,SLmaxVclin,SLmeanVclin,FWHM_Vclin,skyGVclin,bwMnVclin,AzVclin,SLhpVclin,OmegaVclin)

%%%%%%%%%
%% Two ring configuration
% nWant1=10;
% R1=10;
% MinDist1=3;
% type1='random';
% nWant2=10;
% R2=20;
% MinDist2=6;
% type2='random';
% delta=1;
% [xring,yring,zring,count] = TwoCirRandPoint(R1,MinDist1,nWant1,type1,R2,MinDist2,nWant2,type2,delta);
% % [xring,yring,zring,count] = CenteredTwoCirRandPoint(R1,MinDist1,nWant1,type1,R2,MinDist2,nWant2,type2,delta,0,0);
Coord_ring=load("Coord_ring.mat");
xring=Coord_ring.xring;
yring=Coord_ring.yring;
zring=Coord_ring.zring;

%Main/Side Lobe Angular Magnitude for UHF ringed array
AF_Uring=arrayFm(k_U,xring,yring,zring,phi,theta,Az_Elec,El_Elec); %UHF array factor calculation
%%
figure(7)
MLS_ringU= MLSplotter(AF_Uring,NewAntUHF_l,yring,Az_Elec,El_Elec,'YES');
ylim([8 30])
%%
Vuhfring=MLS_ringU.Vbp;
MLUring=MLS_ringU.MainLobe;
SLUring=MLS_ringU.SideLobe;
SLmaxUring=MLS_ringU.maxsl;
SLmeanUring=MLS_ringU.SLmean;
FWHM_Uring=MLS_ringU.FWHM;
skyGUring=MLS_ringU.skyG;
bwMnUring=MLS_ringU.bwmean;
AzUring=MLS_ringU.AzindS;
SLhpUring=MLS_ringU.SLhp;
OmegaUring=MLS_ringU.OmegaSL;
% figure('Name', 'Ringed slice UHF');
% CBPslicePlotter(Vuhfring,Az,El,dEl,0,'b')
%Main/Side Lobe Angular Magnitude for VHF ringed array
AF_Vring=arrayFm(k_V,xring,yring,zring,phi,theta,Az_Elec,El_Elec); %VHF array factor calculation
%%
figure(8)
MLS_ringV = MLSplotter(AF_Vring,NewAntVHF_l,yring,Az_Elec,El_Elec,'YES');
ylim([8 30])
%%
Vvhfring=MLS_ringV.Vbp;
MLVring=MLS_ringV.MainLobe;
SLVring=MLS_ringV.SideLobe;
SLmaxVring=MLS_ringV.maxsl;
SLmeanVring=MLS_ringV.SLmean;
FWHM_Vring=MLS_ringV.FWHM;
skyGVring=MLS_ringV.skyG;
bwMnVring=MLS_ringV.bwmean;
AzVring=MLS_ringV.AzindS;
SLhpVring=MLS_ringV.SLhp;
OmegaVring=MLS_ringV.OmegaSL;
% figure('Name', 'Ringed slice VHF');
% CBPslicePlotter(Vvhfring,Az,El,dEl,0,'b')
% figure('Name', 'Ringed UHF/VHF');
% LeoPackPlotter(MLUring,SLUring,SLmaxUring,SLmeanUring,FWHM_Uring,skyGUring,bwMnUring,AzUring,SLhpUring,OmegaUring,...
%     MLVring,SLVring,SLmaxVring,SLmeanVring,FWHM_Vring,skyGVring,bwMnVring,AzVring,SLhpVring,OmegaVring)

%%%%%%%%%
%Random Array
% minDist=3;%minimum distance between antennas
% N20=20; %number of elements
% r20=10; %array radius baseline
% [xrand,yrand]=GPR(N20,r20,minDist);  %coordinates of array
% zrand=zeros(1,length(xrand));
Coord_rand=load("Coord_rand.mat");
xrand=Coord_rand.xrand;
yrand=Coord_rand.yrand;
zrand=Coord_rand.zrand;
%Main/Side Lobe Angular Magnitude for UHF random array
AF_Urand=arrayFm(k_U,xrand,yrand,zrand,phi,theta,Az_Elec,El_Elec); %UHF array factor calculation
%%
figure(9)
MLS_randU = MLSplotter(AF_Urand,NewAntUHF_l,yrand,Az_Elec,El_Elec,'YES');
ylim([0 30])
%%
Vuhfrand=MLS_randU.Vbp;
MLUrand=MLS_randU.MainLobe;
SLUrand=MLS_randU.SideLobe;
SLmaxUrand=MLS_randU.maxsl;
SLmeanUrand=MLS_randU.SLmean;
FWHM_Urand=MLS_randU.FWHM;
skyGUrand=MLS_randU.skyG;
bwMnUrand=MLS_randU.bwmean;
AzUrand=MLS_randU.AzindS;
SLhpUrand=MLS_randU.SLhp;
OmegaUrand=MLS_randU.OmegaSL;
% figure('Name', 'Random slice UHF');
% CBPslicePlotter(Vuhfrand,Az,El,dEl,0,'b')
%Main/Side Lobe Angular Magnitude for VHF random array
AF_Vrand=arrayFm(k_V,xrand,yrand,zrand,phi,theta,Az_Elec,El_Elec); %VHF array factor calculation
%%
figure(10)
MLS_randV = MLSplotter(AF_Vrand,NewAntVHF_l,yrand,Az_Elec,El_Elec,'YES');
ylim([0 30])
%%
Vvhfrand=MLS_randV.Vbp;
MLVrand=MLS_randV.MainLobe;
SLVrand=MLS_randV.SideLobe;
SLmaxVrand=MLS_randV.maxsl;
SLmeanVrand=MLS_randV.SLmean;
FWHM_Vrand=MLS_randV.FWHM;
skyGVrand=MLS_randV.skyG;
bwMnVrand=MLS_randV.bwmean;
AzVrand=MLS_randV.AzindS;
SLhpVrand=MLS_randV.SLhp;
OmegaVrand=MLS_randV.OmegaSL;
% figure('Name', 'Random slice VHF');
% CBPslicePlotter(Vvhfrand,Az,El,dEl,0,'b')

% figure('Name', 'Random UHF/VHF');
% LeoPackPlotter(MLUrand,SLUrand,SLmaxUrand,SLmeanUrand,FWHM_Urand,skyGUrand,bwMnUrand,AzUrand,SLhpUrand,OmegaUrand,...
%     MLVrand,SLVrand,SLmaxVrand,SLmeanVrand,FWHM_Vrand,skyGVrand,bwMnVrand,AzVrand,SLhpVrand,OmegaVrand)







%Y-shaped array coordinates
% [xYs, yYs, zYs] = coordsYArray(20, 3);
Coord_Ys=load("Coord_Ys.mat");
xYs=Coord_Ys.xYs;
yYs=Coord_Ys.yYs;
zYs=Coord_Ys.zYs;
AF_UYs=arrayFm(k_U,xYs,yYs,zYs,phi,theta,Az_Elec,El_Elec); %UHF array factor calculation
%%
figure(11)
MLS_YsU = MLSplotter(AF_UYs,NewAntUHF_l,yYs,Az_Elec,El_Elec,'YES');
ylim([12 30])
%%
VuhfYs=MLS_YsU.Vbp;
MLUYs=MLS_YsU.MainLobe;
SLUYs=MLS_YsU.SideLobe;
SLmaxUYs=MLS_YsU.maxsl;
SLmeanUYs=MLS_YsU.SLmean;
FWHM_UYs=MLS_YsU.FWHM;
skyGUYs=MLS_YsU.skyG;
bwMnUYs=MLS_YsU.bwmean;
AzUYs=MLS_YsU.AzindS;
SLhpUYs=MLS_YsU.SLhp;
OmegaUYs=MLS_YsU.OmegaSL;

%Main/Side Lobe Angular Magnitude for VHF uniform array
AF_VYs=arrayFm(k_V,xYs,yYs,zYs,phi,theta,Az_Elec,El_Elec); %VHF array factor calculation
%%
figure(12)
MLS_YsV = MLSplotter(AF_VYs,NewAntVHF_l,yYs,Az_Elec,El_Elec,'YES');
ylim([12 30])
%%
VvhfYs=MLS_YsV.Vbp;
MLVYs=MLS_YsV.MainLobe;
SLVYs=MLS_YsV.SideLobe;
SLmaxVYs=MLS_YsV.maxsl;
SLmeanVYs=MLS_YsV.SLmean;
FWHM_VYs=MLS_YsV.FWHM;
skyGVYs=MLS_YsV.skyG;
bwMnVYs=MLS_YsV.bwmean;
AzVYs=MLS_YsV.AzindS;
SLhpVYs=MLS_YsV.SLhp;
OmegaVYs=MLS_YsV.OmegaSL;

% figure('Name', 'Y-Shaped UHF/VHF');
% LeoPackPlotter(MLUYs,SLUYs,SLmaxUYs,SLmeanUYs,FWHM_UYs,skyGUYs,bwMnUYs,AzUYs,SLhpUYs,OmegaUYs,...
%     MLVYs,SLVYs,SLmaxVYs,SLmeanVYs,FWHM_VYs,skyGVYs,bwMnVYs,AzVYs,SLhpVYs,OmegaVYs)
% 
% figure('Name', 'Y-Shaped slice VHF');
% CBPslicePlotter(VuhfYs,Az,El,dEl,0,'b')
% 
% figure('Name', 'Y-Shaped slice VHF');
% CBPslicePlotter(VvhfYs,Az,El,dEl,0,'b')

%%
load ColorLayouts.mat
figure('Name', 'SLL Summary UHF');
subplot(2,1,1)
plot(Az, MLUrand, '-*r', 'LineWidth', 1,'MarkerIndices',1:12:length(MLUrand));
hold on;
MLhpU = 10 * log10(10.^(mean(MLUrand)/10) / 2);
yline(MLhpU, '-.r', 'LineWidth', 1);
plot(Az, SLUrand,'b', 'LineWidth', 1,'Color',RandColor);
plot(Az, SLUuni, 'LineWidth', 1,'Color',UniColor);
plot(Az, SLUlin, 'LineWidth', 1,'Color',LinColor);
plot(Az, SLUclin, 'LineWidth', 1,'Color',ClinColor);
plot(Az, SLUYs, 'LineWidth', 1,'Color',YsColor);
plot(Az, SLUring, 'LineWidth', 1,'Color',RingedColor);
ylabel('Amplitude [dBi]');
xlim([min(Az), max(Az)]);
ylim([-3 40])
xlabel('Azimuthal Angle [\circ]');
% title('General Analysis for UHF Distributions: Side Lobes')
% legend('ML','ML_{HP}','SL(\phi): Random','SL(\phi): Uniform'...
%     , "FontSize", 10, "NumColumns", 2,"Location", "southeast")
legend('ML','ML_{HP}','SL(\phi): Random','SL(\phi): Uniform','SL(\phi): Linear',...
    'SL(\phi): Crosslinear','SL(\phi): Yshaped',...
    'SL(\phi): Ringed', "FontSize", 10, "NumColumns", 4,"Location", "northeast")
grid;
hold off;

% figure('Name', 'SLL Summary VHF');
subplot(2,1,2)
plot(Az, MLVrand, '-*r', 'LineWidth', 1,'MarkerIndices',1:12:length(MLUrand));
hold on;
MLhpV = 10 * log10(10.^(mean(MLVrand)/10) / 2);
yline(MLhpV, '-.r', 'LineWidth', 1);
plot(Az, SLVrand,'b', 'LineWidth', 1,'Color',RandColor);
plot(Az, SLVuni, 'LineWidth', 1,'Color',UniColor);
plot(Az, SLVlin, 'LineWidth', 1,'Color',LinColor);
plot(Az, SLVclin, 'LineWidth', 1,'Color',ClinColor);
plot(Az, SLVYs, 'LineWidth', 1,'Color',YsColor);
plot(Az, SLVring, 'LineWidth', 1,'Color',RingedColor);
ylabel('Amplitude [dBi]');
xlim([min(Az), max(Az)]);
ylim([-3 40])
xlabel('Azimuthal Angle [\circ]');
% title('General Analysis for VHF Distributions: Side Lobes')
% legend('ML','ML_{HP}','SL(\phi): Random','SL(\phi): Uniform'...
%     , "FontSize", 10, "NumColumns", 2,"Location", "southeast")
legend('ML','ML_{HP}','SL(\phi): Random','SL(\phi): Uniform','SL(\phi): Linear',...
    'SL(\phi): Crosslinear','SL(\phi): Yshaped',...
    'SL(\phi): Ringed', "FontSize", 10, "NumColumns", 4,"Location", "northeast")
grid;
hold off;
%%
x1 = ["Uniform", "Linear", "Cross-Linear","Y-shaped", "Ringed", "Random"];
x1 = categorical(x1);
x1 = reordercats(x1, ["Uniform", "Linear", "Cross-Linear","Y-shaped", "Ringed", "Random"]);
y1 = [SLmeanUuni,SLmaxUuni,skyGUuni,FWHM_Uuni,OmegaUuni;...
      SLmeanUlin,SLmaxUlin,skyGUlin,FWHM_Ulin,OmegaUlin;...
      SLmeanUclin,SLmaxUclin,skyGUclin,FWHM_Uclin,OmegaUclin;...
      SLmeanUYs,SLmaxUYs,skyGUYs,FWHM_UYs,OmegaUYs;...
      SLmeanUring,SLmaxUring,skyGUring,FWHM_Uring,OmegaUring;...
      SLmeanUrand,SLmaxUrand,skyGUrand,FWHM_Urand,OmegaUrand];
figure('Name', 'UHF Summary');
% subplot(2,1,1)
b1 = bar(x1, y1);
ylabel('Amplitude')
ylim([0 35])
xlabel('Type of Array')
% title('UHF Summary')
legend('\langleSL\rangle [dBi]', 'SL_{max} [dBi]','MLC ratio [dBi]', 'BW_{HP} [\circ]','\Omega_{SL>HP} [sr]','FontSize',12,'Numcolumns',3)
grid

% Get the x-coordinates for each bar group
x_pos = zeros(size(y1));
for i = 1:length(b1)
    x_pos(:,i) = b1(i).XEndPoints;
end

for i = 1:size(y1,1)      % For each group (rows)
    for j = 1:size(y1,2)  % For each bar in group (columns)
        if j == 5
            labelStr = sprintf('%.4f', y1(i,j));  % Omega: 4 significant figures
        else
            labelStr = sprintf('%.2f', y1(i,j));  % Others: 2 significant figures
        end
        text(x_pos(i,j), y1(i,j), labelStr, ...
            'VerticalAlignment', 'middle', 'HorizontalAlignment', 'left', ...
            'FontSize', 10, 'Color', 'k', 'Rotation', 90)
    end
end



x2 = ["Uniform", "Linear", "Cross-Linear","Y-shaped", "Ringed", "Random"];
x2 = categorical(x2);
x2 = reordercats(x2, ["Uniform", "Linear", "Cross-Linear","Y-shaped", "Ringed", "Random"]);
y2 = [SLmeanVuni,SLmaxVuni,skyGVuni,FWHM_Vuni,OmegaVuni;...
      SLmeanVlin,SLmaxVlin,skyGVlin,FWHM_Vlin,OmegaVlin;...
      SLmeanVclin,SLmaxVclin,skyGVclin,FWHM_Vclin,OmegaVclin;...
      SLmeanVYs,SLmaxVYs,skyGVYs,FWHM_VYs,OmegaVYs;...
      SLmeanVring,SLmaxVring,skyGVring,FWHM_Vring,OmegaVring;...
      SLmeanVrand,SLmaxVrand,skyGVrand,FWHM_Vrand,OmegaVrand];
figure('Name', 'VHF Summary');
% subplot(2,1,2)
b2 = bar(x2, y2);
ylabel('Amplitude')
ylim([0 35])
xlabel('Type of Array')
% title('VHF Summary')
legend('\langleSL\rangle [dBi]', 'SL_{max} [dBi]','MLC ratio [dBi]', 'BW_{HP} [\circ]','\Omega_{SL>HP} [sr]','FontSize',12,'Numcolumns',3)
grid

% Get the x-coordinates for each bar group
x_pos = zeros(size(y2));
for i = 1:length(b2)
    x_pos(:,i) = b2(i).XEndPoints;
end

for i = 1:size(y2,1)      % For each group (rows)
    for j = 1:size(y2,2)  % For each bar in group (columns)
        if j == 5
            labelStr = sprintf('%.4f', y2(i,j));  % Omega: 4 significant figures
        else
            labelStr = sprintf('%.2f', y2(i,j));  % Others: 2 significant figures
        end
        text(x_pos(i,j), y2(i,j), labelStr, ...
            'VerticalAlignment', 'middle', 'HorizontalAlignment', 'left', ...
            'FontSize', 10, 'Color', 'k', 'Rotation', 90)
    end
end




%%

figure;

% Linear
subplot(2,3,1);
plot(xlin, ylin, 'b.');
title('Linear Array Distribution');
xlabel('x [m]');
ylabel('y [m]');
axis equal;
grid
% Random
subplot(2,3,2);
plot(xrand, yrand, 'b.');
title('Random Array Distribution');
xlabel('x [m]');
ylabel('y [m]');
axis equal;
grid
% Ringed
subplot(2,3,3);
plot(xring, yring, 'b.');
title('Ringed Array Distribution');
xlabel('x [m]');
ylabel('y [m]');
axis equal;
grid
% Uniform
subplot(2,3,4);
plot(xuni, yuni, 'b.');
title('Unidorm Array Distribution');
xlabel('x [m]');
ylabel('y [m]');
axis equal;
grid
% Y-shaped
subplot(2,3,5);
plot(xYs, yYs, 'b.');
title('Y-shaped Array Distribution');
xlabel('x [m]');
ylabel('y [m]');
axis equal;
grid
% Cross-linear
subplot(2,3,6);
plot(xclin, yclin, 'b.');
title('Cross-Linear Array Distribution');
xlabel('x [m]');
ylabel('y [m]');
axis equal;
grid