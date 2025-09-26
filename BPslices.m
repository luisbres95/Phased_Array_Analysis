%M-script to plot beam pattern slices to demonstrate different side lobe 
%magnitudes across azimuth domain.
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
load Ant_UHF.mat AntUHF  %yagi-UHF single antenna beam pattern
ax = rotz(Az_Mech)*roty(90-El_Mech); %axis parameter for rotation
NewAntUHF = rotpat(AntUHF,Az,El,ax); %new rotated beam pattern
NewAntUHF_l = 10.^(NewAntUHF/10);%rotated beam pattern in linear scale



% % Random Array
minDist=3;%minimum distance between antennas
N20=20; %number of elements
r20=10; %array radius baseline
[x,y]=GPR(N20,r20,minDist);  %coordinates of array
z=zeros(1,length(x));

AF_U=arrayFm(k_U,x,y,z,phi,theta,Az_Elec,El_Elec); %UHF array factor calculation


% Your code to generate the plot
figure(1)
[Phi, Theta] = meshgrid(phi, theta);
%General beam pattern, cut form
bp_gen=BeamNorm(NewAntUHF, AF_U);
x_gen = bp_gen .* cosd(Theta) .* cosd(Phi);
y_gen = bp_gen .* cosd(Theta) .* sind(Phi);
z_gen = bp_gen .* sind(Theta);
% Hide a quarter of the beam pattern horizontally
% z_gen(:, 1:size(z_gen, 2)/4) = NaN;

% Slice at 0 degrees
bp_slice1 = BeamNorm(NewAntUHF, AF_U);
bp_slice1(:,1:180) = 0;   % Zero out azimuth angles before 0°
bp_slice1(:,182:361) = 0; % Zero out azimuth angles after 0°
x_slice1 = bp_slice1 .* cosd(Theta) .* cosd(Phi);
y_slice1 = bp_slice1 .* cosd(Theta) .* sind(Phi);
z_slice1 = bp_slice1 .* sind(Theta);

% Slice at 180 degrees
bp_slice2 = BeamNorm(NewAntUHF, AF_U);
bp_slice2(:,1:360) = 0;   % Zero out all except 180°
x_slice2 = bp_slice2 .* cosd(Theta) .* cosd(Phi);
y_slice2 = bp_slice2 .* cosd(Theta) .* sind(Phi);
z_slice2 = bp_slice2 .* sind(Theta);

% Slice at 270 degrees (-90 degrees in given azimuth range)
bp_slice3 = BeamNorm(NewAntUHF, AF_U);
bp_slice3(:,1:90) = 0;    % Zero out azimuth angles before -90° (270°)
bp_slice3(:,92:361) = 0;  % Zero out azimuth angles after -90° (270°)
x_slice3 = bp_slice3 .* cosd(Theta) .* cosd(Phi);
y_slice3 = bp_slice3 .* cosd(Theta) .* sind(Phi);
z_slice3 = bp_slice3 .* sind(Theta);


%Plotting Commands
% surf(x_gen,y_gen,z_gen, 'EdgeColor', 'none', 'FaceAlpha', 0.4)
hold on
% % Plot the beam pattern with the cut part
% surf(x_slice1, y_slice1, z_slice1, 'EdgeColor', 'texturemap', 'FaceAlpha', 1);
% surf(x_slice2, y_slice2, z_slice2, 'EdgeColor', 'texturemap', 'FaceAlpha', 1);
% surf(x_slice3, y_slice3, z_slice3, 'EdgeColor', 'texturemap', 'FaceAlpha', 1);
% Contour/edge plotting for each slice
% Slice 1 contour
[xEdge1, yEdge1, zEdge1] = getSliceEdges(x_slice1, y_slice1, z_slice1);
plot3(xEdge1, yEdge1, zEdge1, 'k', 'LineWidth', 1.5);
% Slice 2 contour
[xEdge2, yEdge2, zEdge2] = getSliceEdges(x_slice2, y_slice2, z_slice2);
plot3(xEdge2, yEdge2, zEdge2, 'b', 'LineWidth', 1.5);
% Slice 3 contour
[xEdge3, yEdge3, zEdge3] = getSliceEdges(x_slice3, y_slice3, z_slice3);
plot3(xEdge3, yEdge3, zEdge3, 'r', 'LineWidth', 1.5);

% Adjust figure properties
colormap 'turbo'
view(0, 0)
grid off
xticks([])
yticks([])
zticks([])
set(gcf, 'Color', 'white');
axis off
hold off

% Helper function to get the edges of a slice
function [xEdge, yEdge, zEdge] = getSliceEdges(xSlice, ySlice, zSlice)
    % Extract non-zero edges for contour lines
    edgeIndices = find(~isnan(zSlice) & (zSlice ~= 0));
    xEdge = xSlice(edgeIndices);
    yEdge = ySlice(edgeIndices);
    zEdge = zSlice(edgeIndices);
end