%Live 3D simulation on location of phased array
clear; clear all.; clc;


% Electronic and Mechanical Steering Angles
Az_Elec = 0; % Electronic Azimuthal Steering
El_Elec = 90; % Electronic Elevation Steering
Az_Mech = 0; % Mechanical Azimuthal Steering
El_Mech = 90; % Mechanical Elevation Steering

% Angular Grids
theta = linspace(-90, 90, 361); % Elevation angles
phi = linspace(-180, 180, 361); % Azimuth angles

%Resolution of Az/El domain
dAz=1;
dEl=0.5;
Az=-180:dAz:180;
El=-90:dEl:90;

% Frequency and Wavelength
fcUHF = 435e6;
c = physconst('LightSpeed');
lbU = c / fcUHF;
k_U = 2 * pi / lbU;



%Random Array
minDist=3;
N20=20;
r20=15;
[x20,y20]=GPR(N20,r20,minDist);  
z20=zeros(1,length(x20));

%Matlab tools script version of Beam Pattern Analysis of Side Lobe Magnitude across all azimuth
%angles
stang=[Az_Elec;El_Elec];
E1=[x20;y20;z20];
yagi1UHF=crossYagi_UHF(0,90,0);
arrayUHF = phased.ConformalArray(...
    'Element',yagi1UHF,...
    'ElementPosition',E1,...
    'ElementNormal',[0;0]);
steervec1 = phased.SteeringVector("SensorArray",arrayUHF,...
    'PropagationSpeed',c);
svUHF = steervec1(fcUHF,stang)';
arrayUHF.Taper=svUHF;
% matVuhf=pattern(arrayUHF,fcUHF,Az,El,'PropagationSpeed',c,...
     % 'Type','directivity');





tx = txsite("Name","CARA Ground Station",...
    "Latitude",25.895516934678355, ...
    "Longitude",-97.48224802924295, ...
    "Antenna",arrayUHF,...
    "AntennaHeight",1', ...
    "TransmitterFrequency",fcUHF,...
    "TransmitterPower",1);
f = figure;
if isvalid(f)
    close(f)
end
viewer = siteviewer;
show(tx)
pattern(tx)