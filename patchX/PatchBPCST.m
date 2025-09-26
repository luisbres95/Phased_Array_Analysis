%% CST Farfield to Beam Pattern (361x361 version)
clear; clc; close all;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'
filename = 'beampattern.txt';  
data = readmatrix(filename);

thetaCST = data(:,1);   % polar angle (0 = +z, 90 = xy-plane, 180 = -z)
phiCST   = data(:,2);   % azimuth angle (0..360)
gain     = data(:,3);   % farfield gain (dB)



%% Unique axes
thetaVals = unique(thetaCST);   % 361 values (0:0.5:180)
phiVals   = unique(phiCST);     % 360 values (0:1:359)

nTheta = numel(thetaVals);      % 361
nPhi   = numel(phiVals);        % 360

%% Reshape CST data
BP_theta_phi = reshape(gain, [nTheta, nPhi]);  % 361 x 360

%% Convert to az/el convention
azGrid = phiVals;
azGrid(azGrid > 180) = azGrid(azGrid > 180) - 360;  % wrap [-180,180]
elGrid = 90-thetaVals;

BP_el_az = BP_theta_phi;  % 361 x 360

%% Extend azimuth to 361 (duplicate first col at end)
azGrid361 = -180:1:180;              % 361 samples
VpX = [BP_el_az,BP_el_az(:,1)];  % duplicate first column
VpX = flipud(VpX);
%% Now BP_el_az361 is 361 x 361
size(VpX)




%% Build meshgrid with 361x361 indices
% Theta (polar) goes 0→180 in 0.5° steps (361 points)
thetaVals361 = thetaVals-90;       % already 361 points

% Phi (azimuth) goes -180→180 in 1° steps (361 points)
phiVals361 = -180:1:180;        % 361 points

[Phi, Theta] = meshgrid(phiVals361, thetaVals361);  % both 361x361

% Adjust beam pattern
% Shift gain so minimum is slightly above zero (for plotting radius)
Ant_s =VpX - (min(VpX(:)) - 1);

% Convert spherical → Cartesian
x = Ant_s .* cosd(Theta) .* cosd(Phi);
y = Ant_s .* cosd(Theta) .* sind(Phi);
z = Ant_s .* sind(Theta);

% Plot 3D radiation pattern
figure;
surf(x, y, z, VpX, 'EdgeColor', 'none');  % color by gain
title('3D Radiation Pattern (Az-El, 361x361)');
xlabel('x'); ylabel('y'); zlabel('z');
axis equal;
grid on;
colormap('turbo');
colorbar;
%%
load Ant_UHF.mat AntUHF
% load AntPatchXmat.mat Ant_Patch_X
az1=-180:1:180;
el1=-90:0.5:90;
figure('Name','Yagi-UHF')
CBPslicePlotter(AntUHF,az1,el1,0.5,0,'b')


figure('Name','Patch-X-CST')
CBPslicePlotter(VpX,az1,el1,0.5,0,'b')

% figure('Name','Patch-X-Matlab')
% CBPslicePlotter(Ant_Patch_X,az1,el1,0.5,0,'b')

Ant_Patch_X=VpX;

save('Ant_Patch_X.mat', 'Ant_Patch_X');


