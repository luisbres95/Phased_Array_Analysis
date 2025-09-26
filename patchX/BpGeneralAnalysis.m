%General code for beam pattern analysis (X-band Patch Antenna)
%Copyright 2024 Luis Mario Bres Castro

%This code computes the following results for X-band phased array
%antennas with different array layouts:
%-Side Lobe Angular Magnitude (SL values of elevation cut beam pattern
%across azimuth domain.
%-Side Lobe angular beam width across azimuth domain
%-Beam pattern elevation cut slice
clear; clc; close all;
addpath(genpath('/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'))
%General Parameters
Az_Elec=0; %Electronic Azimuthal Steering Angle
El_Elec=90;  %Electronic Elevation Steering Angle
Az_Mech=0; %Mechanical Azimuthal Steering Angle
El_Mech=90;  %Mechanical Elevation Steering Angle
theta = linspace(-90, 90, 361); % Elevation angles 
phi = linspace(-180, 180, 361); % Azimuth angles 
dAz=1; %azimuth array step
dEl=0.5; %elevation array step
Az=-180:dAz:180; %azimuth array
El=-90:dEl:90; %elevation array
% X-band frequency setup
fcX=8.4145e9; %X-band frequency
c = physconst('LightSpeed'); % speed of light
k_X=2*pi*fcX/c; % X-band wave number
lbX=c/fcX;
% Load patch antenna beam pattern
load Ant_Patch_X.mat Ant_Patch_X
figure('Name', 'Uniform slice X-band');
CBPslicePlotter(Ant_Patch_X,Az,El,dEl,0,'b')
ax = rotz(Az_Mech)*roty(90-El_Mech); %axis parameter for rotation
NewAntX = rotpat(Ant_Patch_X,Az,El,ax); % rotated beam pattern
NewAntX_l = 10.^(NewAntX/10); % linear scale

%%%% Array distributions %%%%
N=64; %number of elements
minDist=0.6*lbX;%minimum distance between antennas
%% Uniform Array
% [xuni, yuni, zuni,~] = uniform_array_coordinates(N, minDist);
% save('CoordX_Uni',"xuni","yuni","zuni");
Coord_uni=load("CoordX_Uni.mat");
xuni=Coord_uni.xuni;
yuni=Coord_uni.yuni;
zuni=Coord_uni.zuni;

AF_Uni=arrayFm(k_X,xuni,yuni,zuni,phi,theta,Az_Elec,El_Elec);
figure(1)
MLS_uni = MLSplotter(AF_Uni,NewAntX_l,yuni,Az_Elec,El_Elec,'YES');
ylim([-9 35])
%%
figure('Name', 'Uniform slice X-band');
CBPslicePlotter(MLS_uni.Vbp,Az,El,dEl,0,'b')

%% Linear Array

% %Linear Array
% xlin=(0:1:N-1)*minDist;
% ylin=zeros(1,length(xlin));
% zlin=ylin;
% save('CoordX_Lin.mat',"xlin","ylin","zlin")
Coord_lin=load("CoordX_Lin.mat");
xlin=Coord_lin.xlin;
ylin=Coord_lin.ylin;
zlin=Coord_lin.zlin;

AF_Lin=arrayFm(k_X,xlin,ylin,zlin,phi,theta,Az_Elec,El_Elec);
figure(2)
MLS_lin= MLSplotter(AF_Lin,NewAntX_l,ylin,Az_Elec,El_Elec,'YES');
ylim([2 35])
%%
figure('Name', 'Linear slice X-band');
CBPslicePlotter(MLS_lin.Vbp,Az,El,dEl,0,'b')

%% Crossed Linear Array
% [xclin,yclin,zclin] = CrossLinearCoords(N,minDist);
% save('CoordX_Clin.mat',"xclin","yclin","zclin")
Coord_clin=load("CoordX_Clin.mat");
xclin=Coord_clin.xclin;
yclin=Coord_clin.yclin;
zclin=Coord_clin.zclin;

AF_CLin=arrayFm(k_X,xclin,yclin,zclin,phi,theta,Az_Elec,El_Elec);
figure(3)
MLS_clin= MLSplotter(AF_CLin,NewAntX_l,yclin,Az_Elec,El_Elec,'YES');
ylim([2 30])
%%
figure('Name', 'Cross-Linear slice X-band');
CBPslicePlotter(MLS_clin.Vbp,Az,El,dEl,150,'b')

%% Ringed Array
% % Two ring configuration
% nWant1=N/2;
% R1=5*lbX;
% MinDist1=minDist;
% type1='random';
% 
% nWant2=N/2;
% R2=10*lbX;
% MinDist2=2*minDist;
% type2='random';
% delta=1;
% [xring,yring,zring,~] = TwoCirRandPoint(R1,MinDist1,nWant1,type1,R2,MinDist2,nWant2,type2,delta);
% save('CoordX_Ring',"xring","yring","zring")
% plot(xring,yring,'b.')

Coord_ring=load("CoordX_Ring.mat");
xring=Coord_ring.xring;
yring=Coord_ring.yring;
zring=Coord_ring.zring;

AF_Ring=arrayFm(k_X,xring,yring,zring,phi,theta,Az_Elec,El_Elec);
figure(4)
MLS_ring= MLSplotter(AF_Ring,NewAntX_l,yring,Az_Elec,El_Elec,'YES');
ylim([4 30])
%%
figure('Name', 'Ringed slice X-band');
CBPslicePlotter(MLS_ring.Vbp,Az,El,dEl,0,'b')

%% Random Array
% Rrand=5*lbX; %array radius baseline
% [xrand,yrand]=GPR(N,Rrand,minDist);  %coordinates of array
% zrand=zeros(1,length(xrand));
% save('CoordX_Rand',"xrand","yrand","zrand")
% plot(xrand,yrand,'b.')

Coord_rand=load("CoordX_Rand.mat");
xrand=Coord_rand.xrand;
yrand=Coord_rand.yrand;
zrand=Coord_rand.zrand;

AF_Rand=arrayFm(k_X,xrand,yrand,zrand,phi,theta,Az_Elec,El_Elec);
figure(5)
MLS_rand= MLSplotter(AF_Rand,NewAntX_l,yrand,Az_Elec,El_Elec,'YES');
ylim([1 30])
%%
figure('Name', 'Random slice X-band');
CBPslicePlotter(MLS_rand.Vbp,Az,El,dEl,0,'b')

%% Y-shaped Array
%Y-shaped array coordinates
% [xYs, yYs, zYs] = coordsYArray(N, minDist);
% save('CoordX_Ys',"xYs","yYs","zYs")
Coord_Ys=load("CoordX_Ys.mat");
xYs=Coord_Ys.xYs;
yYs=Coord_Ys.yYs;
zYs=Coord_Ys.zYs;

AF_Ys=arrayFm(k_X,xYs,yYs,zYs,phi,theta,Az_Elec,El_Elec);
figure(6)
MLS_Ys= MLSplotter(AF_Ys,NewAntX_l,yYs,Az_Elec,El_Elec,'YES');
ylim([12 30])
%%
figure('Name', 'Y-Shaped slice X-band');
CBPslicePlotter(MLS_Ys.Vbp,Az,El,dEl,0,'b')

%% Side Lobe Level Summary
load ColorLayouts.mat
figure('Name', 'SLL Summary X-band');
plot(Az, MLS_rand.SideLobe,'Color',RandColor, 'LineWidth', 1); hold on;
plot(Az, MLS_uni.SideLobe, 'Color',UniColor, 'LineWidth', 1);
plot(Az, MLS_lin.SideLobe, 'Color',LinColor, 'LineWidth', 1);
plot(Az, MLS_clin.SideLobe, 'Color',ClinColor, 'LineWidth', 1);
plot(Az, MLS_Ys.SideLobe, 'Color',YsColor, 'LineWidth', 1);
plot(Az, MLS_ring.SideLobe, 'Color',RingedColor, 'LineWidth', 1);
ylabel('Amplitude [dBi]');
xlim([min(Az), max(Az)]);
ylim([-8 40])
xlabel('Azimuthal Angle [\circ]');
legend('SL(\phi): Random','SL(\phi): Uniform','SL(\phi): Linear',...
    'SL(\phi): Crosslinear','SL(\phi): Yshaped','SL(\phi): Ringed', ...
    "FontSize", 10, "NumColumns", 3, "Location", "northeast")
grid; hold off;
%% X-band Summary Bar Chart using MLS_* structures directly

x1 = ["Uniform", "Linear", "Cross-Linear","Y-shaped", "Ringed", "Random"];
x1 = categorical(x1);
x1 = reordercats(x1, ["Uniform", "Linear", "Cross-Linear","Y-shaped", "Ringed", "Random"]);

% Assemble metrics from MLS_* structs
y1 = [MLS_uni.SLmean, MLS_uni.maxsl, MLS_uni.skyG, MLS_uni.FWHM, MLS_uni.OmegaSL;
      MLS_lin.SLmean, MLS_lin.maxsl, MLS_lin.skyG, MLS_lin.FWHM, MLS_lin.OmegaSL;
      MLS_clin.SLmean, MLS_clin.maxsl, MLS_clin.skyG, MLS_clin.FWHM, MLS_clin.OmegaSL;
      MLS_Ys.SLmean, MLS_Ys.maxsl, MLS_Ys.skyG, MLS_Ys.FWHM, MLS_Ys.OmegaSL;
      MLS_ring.SLmean, MLS_ring.maxsl, MLS_ring.skyG, MLS_ring.FWHM, MLS_ring.OmegaSL;
      MLS_rand.SLmean, MLS_rand.maxsl, MLS_rand.skyG, MLS_rand.FWHM, MLS_rand.OmegaSL];

% Plot bar chart
figure('Name', 'X-band Summary');
b1 = bar(x1, y1);
ylabel('Amplitude / Angle / Solid Angle');
ylim([0 35]);
xlabel('Type of Array');
legend('\langleSL\rangle [dBi]', 'SL_{max} [dBi]', 'MLC ratio [dBi]', 'BW_{HP} [\circ]', '\Omega_{SL>HP} [sr]', ...
       'FontSize',12,'NumColumns',3);
grid on;

% Get x-coordinates for each bar group
x_pos = zeros(size(y1));
for i = 1:length(b1)
    x_pos(:,i) = b1(i).XEndPoints;
end

% Add numeric labels above bars
for i = 1:size(y1,1)      % For each array type
    for j = 1:size(y1,2)  % For each metric
        if j == 5
            labelStr = sprintf('%.4f', y1(i,j));  % Omega: 4 significant figures
        else
            labelStr = sprintf('%.2f', y1(i,j));  % Other metrics: 2 decimal places
        end
        text(x_pos(i,j), y1(i,j), labelStr, ...
             'VerticalAlignment', 'middle', 'HorizontalAlignment', 'left', ...
             'FontSize', 10, 'Color', 'k', 'Rotation', 90);
    end
end
