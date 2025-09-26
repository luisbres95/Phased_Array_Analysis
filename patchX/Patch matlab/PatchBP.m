clc; clear; clear all.;


freq = 8.25e9;
d = dielectric("FR4");
eps=4.3;
d.EpsilonR = eps;
h=0.9e-3;
d.Thickness = h;


patch = designPatchAntenna(freq,  4.3, 0.9e-3, 50)


% % === Constants and Substrate ===
% freq = 8.13e9;           % Center frequency (Hz)
% h = 0.8e-3;              % Substrate height
% er = 4.3;                % Dielectric constant
% d = dielectric('FR4');
% d.EpsilonR = er;
% % d.LossTangent=0.025;
% % === Patch Dimensions ===
L = 8.05e-3;
W = 11.685586090982e-3;

Lg = L + 6*h;
Wg = W + 6*h;
% === Frequency Sweep ===
freq_range = linspace(7.5e9, 9e9, 20);
% feed=[-0.566666666666667*L/2,0];
feed=[-3.16e-3,0];
% Create patch antenna with given feed offset
patchAnt = patchMicrostrip("Height", h, ...
                               "Length", L, ...
                               "Width", W, ...
                               "GroundPlaneLength", Lg, ...
                               "GroundPlaneWidth", Wg, ...
                               "Substrate", d, ...
                               "FeedOffset", feed);
%% S-parameters
s=sparameters(patchAnt,freq_range,50);
figure('Name','S-Parameters')
rfplot(s)
%% Frequency sweep of main lobe magnitude of beam pattern

figure('Name','Freq ML sweep')
pattern(patchAnt, freq_range, 0, 90,CoordinateSystem="rectangular");
%% Impedance
figure('Name','Impedance');
impedance(patchAnt, linspace(7e9, 9e9, 50));  % Frequency sweep
title('Input Impedance vs Frequency');
%% Visualize antenna
figure('Name','Antenna Display');
show(patchAnt);
title('Patch Antenna Geometry');
%% ==== Plot 3D Radiation Pattern at Resonant Frequency ====
dAz=1; %azimuith array step
dEl=0.5; %elevation array step
Az=-180:dAz:180; %azimuth array
El=-90:dEl:90; %elevation array
% % Compute radiation pattern
[pat, az, el] = pattern(patchAnt, freq, Az, El);

figure('Name','Beam Pattern')
pattern(patchAnt, freq, Az, El);

Ant_Patch_X=pat;
save('Ant_Patch_X.mat','Ant_Patch_X')
