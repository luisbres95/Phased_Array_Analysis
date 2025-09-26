% % Yagi-Uda antenna parameters
clear; clear all.; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'
% U1=( n*( I0^2 )*( ( cos(k0*L*cos(theta-(pi/2))/2) - cos(k0*L/2) )./ sin(theta-(pi/2)) ).^2 )/(8*(pi)^2);
% Define parameters
c = 3e8; % speed of light in m/s
freq0 = 435e6; % frequency in Hz
lambda0 = c./freq0;
k0=2*pi/lambda0;
L=0.5*lambda0;

theta = linspace(-pi/2,pi/2,361); % Angle theta range (-90 to 90 degrees)
phi = linspace(-2*pi, 2*pi, 361); % Angle phi range (0 to 360 degrees)

% Initialize arrays for radiation pattern
E_theta = zeros(length(theta), length(phi));
E_phi = zeros(length(theta), length(phi));

% Constants
mu = 4*pi*1e-7; % Permeability of free space
eps = 8.854e-12; % Permittivity of free space
eta = sqrt(mu/eps); % Intrinsic impedance of free space

% Calculate radiation pattern
for i = 1:length(theta)
    for j = 1:length(phi)
        % Calculate electric field components
        E_theta(i,j) = ((cos(k0*L*cos(theta(i)-(pi/2))/2) - cos(k0*L/2) )./ sin(theta(i)-(pi/2)) ).^2*eta/(8*(pi)^2);
        E_phi(i,j) = E_theta(i,j)/eta;
    end
end

% a_xpol=[pi/2,0,0];
% [E_mag_norm,xdir1_x,ydir1_x,zdir1_x] = BP_rot(Phi,Theta,E_mag_norm,a_xpol(1),a_xpol(2),a_xpol(3));


% Normalize E-field magnitude
E_mag = sqrt(abs(E_theta).^2 + abs(E_phi).^2);
E_mag_norm = (E_mag ./ max(max(E_mag)));


[Phi, Theta] = meshgrid(phi, theta);
[x1,y1,z1]=sph2cart(Phi,Theta,E_mag_norm);
% Plotting
figure;
subplot(1,2,1)
surf(x1, y1, z1);
colormap turbo
shading interp
title('3D Beam Pattern of Dipole Antenna');
xlabel('X');
ylabel('Y');
zlabel('Z');
%%%%%
dz = [0, 0.1*lambda0, 0.2*lambda0, 0.3*lambda0, 0.4*lambda0,0.5*lambda0,0.6*lambda0];
x_a=zeros(1,length(dz));
y_a=x_a;

afactor1=arrayFm(k0,dz,y_a,x_a,rad2deg(phi),rad2deg(theta),0,0);
BP_tot=abs(E_mag_norm.*afactor1).^2;
[x2,y2,z2]=sph2cart(Phi,Theta,BP_tot);
subplot(1,2,2)
surf(x2, y2, z2);
colormap turbo
shading interp
title('3D Beam Pattern of Yagi Antenna');
xlabel('X');
ylabel('Y');
zlabel('Z');