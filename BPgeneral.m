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
CBPslicePlotter(AntUHF,Az,El,dEl,Az_Elec,'b')
%%
ax = rotz(Az_Mech)*roty(90-El_Mech); %axis parameter for rotation
NewAntUHF = rotpat(AntUHF,Az,El,ax); %new rotated beam pattern
NewAntUHF_l = 10.^(NewAntUHF/10);%rotated beam pattern in linear scale

NewAntVHF=rotpat(AntVHF,Az,El,ax); %axis parameter for rotation
NewAntVHF_l = 10.^(NewAntVHF/10); %new rotated beam pattern
Az_st_ind=find(Az==Az_Elec); %rotated beam pattern in linear scale

%Array distributions

% % % Random Array
% lambdaU=c/fcUHF;
% minDist=3;%minimum distance between antennas
% N20=20; %number of elements
% r20=13; %array radius baseline
% [x,y]=GPR(N20,r20,minDist);  %coordinates of array
% z=zeros(1,length(x));
% figure(1)
% hold on
% plot(x,y,'b.')
% grid
% % Define the length of the scale bar
% scale_length = 1; % Define the length of the scale bar
% 
% % Position of the scale bar
% x_bar_start = -10; % Starting x position
% y_bar_position = -10; % y position where the bar will be placed
% 
% % Draw the scale bar using 'line' function
% line([x_bar_start, x_bar_start + scale_length], [y_bar_position, y_bar_position], 'Color', 'k', 'LineWidth', 3);
% line([x_bar_start, x_bar_start], [y_bar_position, y_bar_position+ scale_length], 'Color', 'k', 'LineWidth', 3);
% % Optionally, label the scale bar
% text(x_bar_start + scale_length/2, y_bar_position - 0.5, [num2str(scale_length) ' m'], 'HorizontalAlignment', 'center','FontSize',10);
% text(x_bar_start -1, y_bar_position+ scale_length/2, [num2str(scale_length) ' m'], 'HorizontalAlignment', 'center');
% for i = 1:length(x)
%     % Display each coordinate near the respective data point
%     text(x(i), y(i), ['(' num2str(x(i),3) ',' num2str(y(i),3) ')'], ...
%         'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'right', 'FontSize', 10, 'Color', 'k');
% end
% xlim([-16 14])
% ylim([-15 15])
% title('Phased Array Layout')
% xlabel('X-axis [m]')
% ylabel('Y-axis [m]')
% hold off

%Uniform Array
Coord_uni=[0 3 6 9 0 3 6 9 0 3 6 9 0 3 6 9 0 3 6 9;...
                0 0 0 0 3 3 3 3 6 6 6 6 9 9 9 9 12 12 12 12;...
                0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0];
x=Coord_uni(1,:);
y=Coord_uni(2,:);
z=Coord_uni(3,:);

% %Linear Array
% x=(0:1:5)*k_U/2;
% y=zeros(1,length(x));
% z=y;

% %Random+Fixed Array
% num_elements = 9;
% separation_distance = 3;
% [X0, Y0] = uniform_array_coordinates(num_elements, separation_distance);
% minDist=3;
% Nrandom=11;
% r=10;
% [X,Y]=pseudoPoints(Nrandom,r,minDist,X0,Y0);
% x=[X0,X];
% y=[Y0,Y];
% z=zeros(1,length(x));

% % Two ring configuration
% nWant1=9;
% R1=10;
% MinDist1=3;
% type1='ring';
% 
% nWant2=10;
% R2=20;
% MinDist2=6;
% type2='ring';
% delta=1;
% [x,y,z,count] = TwoCirRandPoint(R1,MinDist1,nWant1,type1,R2,MinDist2,nWant2,type2,delta);

% %Y-shaped array coordinates
% [x, y, z] = coordsYArray(20, 3);


% Amp_w=[0.1,.1,1,1,.1,0.1];

AF_U=arrayFm(k_U,x,y,z,phi,theta,Az_Elec,El_Elec); %UHF array factor calculation
AF_V=arrayFm(k_V,x,y,z,phi,theta,Az_Elec,El_Elec); %VHF array factor calculation

%Main/Side Lobe Angular Magnitude for UHF array
figure(1)
MLS_plot1 = MLSplotter(AF_U,NewAntUHF_l,y,Az_Elec,El_Elec,'YES');
Vuhf=MLS_plot1.Vbp;
BWhp=MLS_plot1.FWHM;
ML=MLS_plot1.MainLobe;
SL=MLS_plot1.SideLobe;
Az0=find(Az==Az_Elec);
SL0=SL(Az0);
SLind=MLS_plot1.indSL;
figure(2)
CBPslicePlotter(Vuhf,Az,El,dEl,Az_Elec,'k')
% Create polar rectangle
BWhalf=mean(BWhp)/2;
thetaML = deg2rad([90-BWhalf 90]);
radiiML = [-40 max(ML)];
polarregion(thetaML,radiiML,"FaceColor",'r')

thSL=El(SLind(Az0));
thetaSL=deg2rad([thSL-BWhalf thSL+BWhalf]);
radiiSL=[-40 SL0];
polarregion(thetaSL,radiiSL,"FaceColor",'b')

thetaML_1=deg2rad([90 90+mean(BWhp)/2]);

thetaSL_1=deg2rad([(180-thSL-BWhalf) (180-thSL+BWhalf)]);
polarregion(thetaML_1,radiiML,"FaceColor",'r')
polarregion(thetaSL_1,radiiSL,"FaceColor",'b')

theta3 =deg2rad(90-BWhalf);         % 90 degrees in radians
r3 = linspace(-40, max(ML), 10); % Varying radius from 0 to 5
theta4 =deg2rad(90+BWhalf);
polarplot(theta3 * ones(size(r3)), r3, 'g'); 
polarplot(theta4 * ones(size(r3)), r3, 'g'); 

hold off
Vuhf=MLS_plot1.Vbp;
figure(3)
CBPslicePlotter(Vuhf,Az,El,dEl,Az_Elec,'b')
hold on
% Define a circle with radius MLhp
ML=MLS_plot1.MainLobe;
MLhp = 10*log10(0.5*10.^(mean(ML)/10)); % Calculate MLhp
theta_p = linspace(0, 2*pi, 361); % Full circle angles
radius = MLhp * ones(size(theta_p)); % Constant radius for the circle
polarplot(theta_p, radius, 'r', 'LineWidth', 0.1) % Plot the half-power circle
hold off
%%
figure(2)
MLS_plot2 = MLSplotter(AF_V,NewAntVHF_l,y,Az_Elec,El_Elec,'YES');
Vvhf=MLS_plot2.Vbp;
figure(3)
CBPslicePlotter(Vuhf,Az,El,dEl,0,'b')
figure(4)
CBPslicePlotter(Vvhf,Az,El,dEl,0,'b')

figure(6)
% tiledlayout(3, 2, 'TileSpacing', 'tight', 'Padding', 'none');
nexttile;
MLS_plot = MLSplotter(AF_U,NewAntUHF_l,y,Az_Elec,El_Elec,'YES');

Vuhf=MLS_plot.Vbp;
MainLobeU=MLS_plot.MainLobe;
SideLobeU=MLS_plot.SideLobe;
SLmaxU=MLS_plot.maxsl;
SLmeanU=MLS_plot.SLmean;
FWHM_U=MLS_plot.FWHM;
skyGU=MLS_plot.skyG;








SLsolid= SLhalfpower(Vuhf,Az,Az_Elec,El,El_Elec,y);

SLhp=SLsolid.SLhp_sum;
Vuhf_TP=SLsolid.Vbp_TP;
Vuhf_new=SLsolid.Vbp_new;
Vbp_TP_Az_lin=SLsolid.Vbp_TP_Az_lin;
OmegaSL=SLsolid.Omega_sidelobe;
Vbp_new_lin=SLsolid.Vbp_new_lin;

Vbp_TP_Az_dB=10*log10(Vbp_TP_Az_lin);





% nexttile;
figure(7)
plot(Az,Vuhf_TP)
grid
% title('P_{Cont} in Azimuth Plane')
yline(Vbp_TP_Az_dB)
xlabel('Azimuth angle [\circ]')
ylabel('Power Density [dBi/\circ]')
ylim([0 max(Vuhf_TP)+3])
xlim([min(Az) max(Az)])
legend({['Power density | N_{SL>HP}: ',num2str(SLhp),' peaks'],...
    ['Total Power Density: ',num2str(Vbp_TP_Az_dB,4),' dBi | \Omega: ',num2str(sum(OmegaSL)/pi,4),'\pi sr']},'FontSize',10);
% ['Total Power Density: ',num2str(10.^(Vbp_TP_Az/10))]

[Az1,Az2] = AzPair(Az,0);


% nexttile;
figure(8)
totBPslice= reshape([Vuhf_new(:, Az1); flip(Vuhf_new(:, Az2))], 1, []);

plot((totBPslice))
hold on
grid
xlabel('elevation angle')
ylabel('Magnitude')
title('Beam pattern slice | Elevation Domain | Vbp<HP=0 | No ML')
hold off

MLhp = 10*log10(0.5*10.^(mean(MainLobeU)/10)); % Calculate MLhp
fullEl = deg2rad(El); % Convert to radians
theta_2U = -deg2rad(90:dEl:270);


% nexttile;
figure(9)
polarplot(fullEl, Vuhf(:,Az1), 'b') % First beam pattern
hold on
polarplot(theta_2U, Vuhf(:,Az2), 'b') % Second beam pattern

% Define a circle with radius MLhp
theta_p = linspace(0, 2*pi, 361); % Full circle angles
radius = MLhp * ones(size(theta_p)); % Constant radius for the circle
polarplot(theta_p, radius, 'r', 'LineWidth', 0.1) % Plot the half-power circle


% Adjust radial limits
min_tU = [min(Vuhf(:,181)) min(Vuhf(:,361))];
max_tU = [max(Vuhf(:,181)) max(Vuhf(:,361))];
rlim([0.5*min(min_tU) max(max_tU)])
hold off

% nexttile;
figure(10)
[V_phithetaU,phiU,thetaU] = azel2phithetapat(Vuhf_new,Az,El);
V_newU=V_phithetaU(:,1:181);
V_phithetaU(V_phithetaU == eps) = 0;
[numcluster]=clusterSolidAngle(V_phithetaU, phiU, thetaU, 'YES');


% nexttile;
figure(11)
solid_angle_plot(sum(OmegaSL),Vbp_new_lin)



% 
% figure(4)
% [V_phithetaU,phiU,thetaU] = azel2phithetapat(Vuhf_new,Az,El);
% V_newU=V_phithetaU(:,1:181);
% V_phithetaU(V_phithetaU == eps) = 0;
% [numcluster]=clusterSolidAngle(V_phithetaU, phiU, thetaU, 'YES');
% 
% figure(5)
% solid_angle_plot(sum(OmegaSL),Vbp_new_lin)

% figure('Name', 'VHF');
% AF_V=arrayFm(k_V,x,y,z,phi,theta,Az_Elec,El_Elec); %VHF array factor calculation


% % Main/Side Lobe Angular Magnitude for VHF array
% 
% [Vvhf,MainLobeV,SideLobeV,SLmaxV,SLmeanV,FWHM_V] = MLSplotter(AF_V,NewAntVHF_l,y,Az_Elec,El_Elec,'YES');
% figure(4)
% CBPslicePlotter(Vvhf,Az,El,dEl,0,'b')

% [~,~,ind,~,~,~] = MSL_extractor(Vuhf,Az_Elec,El_Elec,Az,El,y);

% figure(2)
% CBPslicePlotter(Vuhf,Az,El,dEl,0,'b')
% 
% figure(3)
% 
% % Convert elevation angle indices to corresponding theta values
% thetaSideLobes = theta(ind); % Elevation angles for side lobes
% 
% % Generate phi values for plotting; adjust this based on your slice needs
% phiSideLobes = linspace(-180, 180, length(SideLobeU)); % Example, adjust as needed
% 
% % Prepare to extract corresponding x, y, z values for side lobes
% x_lobes = (SideLobeU+5) .* cosd(thetaSideLobes) .* cosd(phiSideLobes);
% y_lobes =(SideLobeU+5).* cosd(thetaSideLobes) .* sind(phiSideLobes);
% z_lobes = (SideLobeU+5).* sind(thetaSideLobes);
% 
% 
% 
% 
% [Phi, Theta] = meshgrid(phi, theta);
% %General beam pattern, cut form
% bp_gen=BeamNorm(NewAntUHF, AF_U);
% x_gen = bp_gen .* cosd(Theta) .* cosd(Phi);
% y_gen = bp_gen .* cosd(Theta) .* sind(Phi);
% z_gen = bp_gen .* sind(Theta);
% surf(x_gen,y_gen,z_gen, 'EdgeColor', 'none', 'FaceAlpha', 0.1)
% hold on
% hold on
% plot3(x_lobes, y_lobes, z_lobes, 'k', 'LineWidth', 3); % Red lines for side lobes
% 
% 
% colormap 'turbo'
% view(0, 0)
% grid off
% xticks([])
% yticks([])
% zticks([])
% set(gcf, 'Color', 'white');
% axis off
% hold off