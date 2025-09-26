%Side Lobe Magnitude Across all Azimuth angles comparison study
clear; clear all.; clc;
%Custom script version of Beam Pattern Analysis of Side Lobe Magnitude across all azimuth
%angles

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


% Load Antenna Pattern
load Ant_UHF.mat AntUHF

% Rotate Antenna Pattern
ax = rotz(Az_Mech)*roty(90-El_Mech);
NewAntUHF = rotpat(AntUHF,Az,El,ax);
Az_st_ind=find(Az==Az_Elec);

%Random Array
minDist=3;
N20=20;
r20=15;
[x20,y20]=GPR(N20,r20,minDist);  
z20=zeros(1,length(x20));

% Normalized power pattern by the maximum magnitude of the array factor
AF_U=arrayFm(k_U,x20,y20,z20,phi,theta,Az_Elec,El_Elec); %array factor calculation

% Combine the normalized power pattern with the antenna pattern (assuming NewAntUHF is in dB)
% Convert the antenna pattern from dB to linear scale
NewAntUHF_linear = 10.^(NewAntUHF/10);

% Combine the normalized array factor pattern with the antenna pattern (both in linear scale)
combined_pattern = AF_U .* NewAntUHF_linear;

% Convert the combined pattern back to dB
Vuhf = 10 * log10(combined_pattern);


% Why Normalizing by Maximum Power Pattern Leads to Lower Directivity
% Normalization by Maximum Power Pattern:
% 
% When you normalize by the maximum power pattern, the peak value becomes 1.
% This affects the directivity because directivity depends on the relative intensity distribution,
% and setting the peak value to 1 changes the distribution and scaling.
% Normalization by Maximum Magnitude of AF:
% 
% Normalizing by the maximum magnitude of the array factor preserves the relative distribution 
% and peak values better, leading to a more accurate representation of directivity.
% This method ensures that the peak gain is correctly represented when combined with the 
% antenna pattern.

% Summary
% Normalization by Maximum Power Pattern: Alters the distribution and reduces the apparent directivity.
% Normalization by Maximum Magnitude of Array Factor: Preserves the directivity and 
% gain characteristics better,leading to the correct representation of the peak directivity when 
% combined with the antenna pattern.

[MainLobeUHF,SideLobeUHF,indUHF,bwUHF] = MSL_extractor(Vuhf,Az_Elec,El_Elec,Az,El,y20);
% MSL_extractor(Vbp,Az_Elec,El_Elec,Az,El,y);
MainLobeU=MainLobeUHF;
SideLobeU=SideLobeUHF;
SLmeanU=mean(SideLobeU);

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
matVuhf=pattern(arrayUHF,fcUHF,Az,El,'PropagationSpeed',c,...
     'Type','directivity');

[MainLobeUHF2,SideLobeUHF2,indUHF2,bwUHF2] = MSL_extractor(matVuhf,Az_Elec,El_Elec,Az,El,y20);
% MSL_extractor(Vbp,Az_Elec,El_Elec,Az,El,y);
MainLobeU2=MainLobeUHF2;
SideLobeU2=SideLobeUHF2;
SLmeanU2=mean(SideLobeU2);


%Plotting
figure(1)
plot(Az,MainLobeU,'r');
hold on
plot(Az,SideLobeU,'b');
plot(Az,MainLobeU2,'r-.');
plot(Az,SideLobeU2,'b-.');
ylabel('Amplitude [dBi]');
ylim([0 37]);
xlim([min(Az) max(Az)]);
xlabel('Azimuthal Angle');
grid
legend({'MLL: Custom Script','SLL: Custom Script','MLL: Matlab Tools script','SLL: Matlab Tools script'})
hold off;

