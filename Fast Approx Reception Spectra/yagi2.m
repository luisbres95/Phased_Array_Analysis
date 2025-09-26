% Yagi-Uda antenna parameters
clear; clear all.; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'
freq = linspace(350e6, 500e6, 200); % Frequency range from 400 MHz to 500 MHz
c = 3e8; % speed of light in m/s
freq0 = 435e6; % frequency in Hz
lambda0 = c./freq0;
lambda = c./freq;
k=2*pi./lambda;
k0=2*pi/lambda0;


% Yagi-Uda antenna geometry (Use the same parameters as before)
d = 0.5*lambda0; % element spacing
L =0.25*lambda0; % dipole length
r = 0.5*lambda0; % reflector length
% spacing = [0.2*lambda0, (0.2+0.25)*lambda0, (0.2+0.25+0.3)*lambda0, (0.2+0.25+0.3+0.35)*lambda0, (0.2+0.25+0.3+0.35+0.4)*lambda0, (0.2+0.25+0.3+0.35+0.4+0.45)*lambda0]; % spacing between directors
spacing = [0.2*lambda0, (0.25)*lambda0, (0.3)*lambda0, (0.35)*lambda0, (0.4)*lambda0, (0.45)*lambda0]; % spacing between directors

% deltayagi=convlength(6.75,'in','m');
% spacingy=spacing+deltayagi;
% Number of directors and their lengths
num_directors = length(spacing);
director_lengths = linspace(0.1*lambda0, 0.3*lambda0, num_directors);

% Subarray offset distance (5 cm)
% offset_distance = 0.05; % 5 cm offset
theta1 = linspace(-pi/2, pi/2, 361); % elevation angles
theta1(181)=0.1;
phi1 = linspace(-pi, pi, 361); % azimuth angles
[theta, phi] = meshgrid(theta1, phi1); % create meshgrid
% Loop over the frequency range
rod_length = 1.75; % central rod length (perpendicular to elements)


% Boom parameters
boom_length = 0.9*lambda0; % Length of the boom
boom_diameter = 0.01*lambda0; % Diameter of the boom





% Initialize the array factors for x and y polarizations
%X-polarization
AF_x = zeros(size(theta));
F_reflector=zeros(size(theta));
F_reflector0=zeros(size(theta));
F_dipole_x=zeros(size(theta));
F_directors=zeros(size(theta));
F_dipole_x0=zeros(size(theta));
F_director11=zeros(size(theta));
F_director22=zeros(size(theta));
F_director33=zeros(size(theta));
F_director44=zeros(size(theta));
F_director55=zeros(size(theta));
F_director66=zeros(size(theta));
F_director1=zeros(size(theta));
F_director2=zeros(size(theta));
F_director3=zeros(size(theta));
F_director4=zeros(size(theta));
F_director5=zeros(size(theta));
F_director6=zeros(size(theta));
%
beta=-pi/2;
phase=-1j*exp(-1j*beta);
%
F_boom0=zeros(size(theta));
F_boom = zeros(size(theta));
%
AF=zeros(size(theta));
AF_f=zeros(size(freq));
%
freq435=find(freq>433e6 & freq<437e6);
dr=-1;
deltak=2*pi*(1./lambda);
deltak1=2*pi*(1./lambda);
xr=zeros(size(theta));
yr=zeros(size(theta));
zr=zeros(size(theta));
for freq_idx = 1:length(freq)
    %Reflector
    F_reflector0(:,:,(freq_idx))= exp(-1j*deltak1(freq_idx)*dr*sin(theta)).*...
        phase.*(cos((deltak(freq_idx)*r/2)*cos(theta+beta)) - cos(deltak(freq_idx)*r/2)) ./ sin(theta+beta);
    [F_reflector(:,:,(freq_idx)),xr(:,:,(freq_idx)),yr(:,:,(freq_idx)),zr(:,:,(freq_idx))]=BP_rot(phi,theta,F_reflector0(:,:,freq_idx),pi/2,0,0);
    %Dipole
    F_dipole_x0(:,:,(freq_idx))= exp(-1j*deltak1(freq_idx)*d*sin(theta)).*...
        phase.*(cos((deltak(freq_idx)*L/2)*cos(theta+beta)) - cos(deltak(freq_idx)*L/2)) ./ sin(theta+beta);
    [F_dipole_x(:,:,freq_idx),xd(:,:,freq_idx),yd(:,:,freq_idx),zd(:,:,freq_idx)] = BP_rot(phi,theta,F_dipole_x0(:,:,freq_idx),pi/2,0,0);
    %Boom
    F_boom(:,:,(freq_idx))= exp(-1j*deltak1(freq_idx)*d*sin(theta)).*...
        (cos((deltak(freq_idx)*boom_length/2)*cos(theta+beta)) - cos(deltak(freq_idx)*boom_length/2)) ./ sin(theta+beta);
    %Directors
    F_director11(:,:,(freq_idx))=exp(-1j*deltak1(freq_idx)*spacing(1)*sin(theta)).*...
        phase.*(cos(deltak(freq_idx).*director_lengths(1)/2*cos(theta+beta))-cos(deltak(freq_idx).*director_lengths(1)/2))./sin(theta+beta);
    [F_director1(:,:,(freq_idx)),xdir(:,:,freq_idx),ydir(:,:,freq_idx),zdir(:,:,freq_idx)] = BP_rot(phi,theta,F_director11(:,:,(freq_idx)),pi/2,0,0);
    %
    F_director22(:,:,(freq_idx))=exp(-1j*deltak1(freq_idx)*spacing(2)*sin(theta)).*...
        phase.*(cos(deltak(freq_idx).*director_lengths(2)/2*cos(theta+beta))-cos(deltak(freq_idx).*director_lengths(2)/2))./sin(theta+beta);
    [F_director2(:,:,(freq_idx)),~,~,~] = BP_rot(phi,theta,F_director22(:,:,(freq_idx)),pi/2,0,0);
    %
    F_director33(:,:,(freq_idx))=exp(-1j*deltak1(freq_idx)*spacing(3)*sin(theta)).*...
        phase.*(cos(deltak(freq_idx).*director_lengths(3)/2*cos(theta+beta))-cos(deltak(freq_idx).*director_lengths(3)/2))./sin(theta+beta);
    [F_director3(:,:,(freq_idx)),~,~,~] = BP_rot(phi,theta,F_director33(:,:,(freq_idx)),pi/2,0,0);
    %
    F_director44(:,:,(freq_idx)) =exp(-1j*deltak1(freq_idx)*spacing(4)*sin(theta)).*...
        phase.*(cos(deltak(freq_idx).*director_lengths(4)/2*cos(theta+beta))-cos(deltak(freq_idx).*director_lengths(4)/2))./sin(theta+beta);
    [F_director4(:,:,(freq_idx)),~,~,~] = BP_rot(phi,theta,F_director44(:,:,(freq_idx)),pi/2,0,0);
    %
    F_director55(:,:,(freq_idx)) =exp(-1j*deltak1(freq_idx)*spacing(5)*sin(theta)).*...
        phase.*(cos(deltak(freq_idx).*director_lengths(5)/2*cos(theta+beta))-cos(deltak(freq_idx).*director_lengths(5)/2))./sin(theta+beta);
    [F_director5(:,:,(freq_idx)),~,~,~] = BP_rot(phi,theta,F_director55(:,:,(freq_idx)),pi/2,0,0);
    %
    F_director66(:,:,(freq_idx)) =exp(-1j*deltak1(freq_idx)*spacing(6)*sin(theta)).*...
        phase.*(cos(deltak(freq_idx).*director_lengths(6)/2*cos(theta+beta))-cos(deltak(freq_idx).*director_lengths(6)/2))./sin(theta+beta);
    [F_director6(:,:,(freq_idx)),~,~,~] = BP_rot(phi,theta,F_director66(:,:,(freq_idx)),pi/2,0,0);
    %
    F_directors(:, :,freq_idx) = F_director1(:,:,(freq_idx))+F_director2(:,:,(freq_idx))+F_director3(:,:,(freq_idx))+...
        F_director4(:,:,(freq_idx))+F_director5(:,:,(freq_idx))+F_director6(:,:,(freq_idx));
    %Array Factor for X-polarization
    AF_x(:,:,(freq_idx)) =(F_reflector(:,:,(freq_idx)))+(F_dipole_x(:,:,(freq_idx))) +(F_directors(:,:,(freq_idx)))+(F_boom(:, :,freq_idx)) ;
    %Total Array Factor
    AF(:,:,(freq_idx))= abs(AF_x(:,:,(freq_idx))).^2;
   %Main Lobe
    AF_f(freq_idx)=max(max(AF(:,:,(freq_idx))));
end

% Plot the return loss spectrum
figure(1)
subplot(2,3,1)
plot(freq/1e6, AF_f, 'b', 'LineWidth', 2);
xlabel('Frequency (MHz)');
ylabel('Return Loss (dB)');
title('Main Lobe Magnitude Spectrum of Yagi-Uda Antenna');
grid on;

subplot(2,3,2)
[xf,yf,zf]=sph2cart(phi,theta,AF(:,:,freq435(1)));
surf(xf, yf, zf,AF(:,:,freq435(1)),'EdgeColor','flat');
xlabel('X');
ylabel('Y');
zlabel('Z');
title('Total Beam pattern');
colormap turbo

subplot(2,3,3)
dBr=abs(F_reflector(:,:,freq435(1))).^2;
surf(xr(:,:,freq435(1)),yr(:,:,freq435(1)),zr(:,:,freq435(1)),dBr,'EdgeColor','flat');
xlabel('X');
ylabel('Y');
zlabel('Z');
title('Reflector');
colormap turbo

subplot(2,3,4)
dBd=abs(F_dipole_x(:,:,freq435(1))).^2;
surf(xd(:,:,freq435(1)),yd(:,:,freq435(1)),zd(:,:,freq435(1)),dBd,'EdgeColor','flat');
xlabel('X');
ylabel('Y');
zlabel('Z');
title('Dipole');
colormap turbo

subplot(2,3,5)
dBboom=abs(F_boom(:,:,freq435(1))).^2;
xboom=dBboom.*cos(theta).*cos(phi);
yboom=dBboom.*cos(theta).*sin(phi);
zboom=dBboom.*sin(theta);
surf(xboom,yboom,zboom,dBboom,'EdgeColor','flat');
xlabel('X');
ylabel('Y');
zlabel('Z');
title('Boom');
colormap turbo

subplot(2,3,6)
dBdir=abs(F_director1(:,:,freq435(1))).^2;
surf(xdir(:,:,freq435(1)),ydir(:,:,freq435(1)),zdir(:,:,freq435(1)),dBdir,'EdgeColor','flat');
xlabel('X');
ylabel('Y');
zlabel('Z');
title('Director');
colormap turbo
