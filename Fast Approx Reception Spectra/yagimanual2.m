% Yagi-Uda antenna parameters
clear; clear all.; clc;
addpath '/Users/luisbres/Desktop/GroundStation Research/Phased Array Research'
c = 3e8; % speed of light in m/s
freq0 = 435e6; % frequency in Hz
lambda0 = c./freq0;
k0=2*pi/lambda0;
% Yagi-Uda antenna geometry (Use the same parameters as before)

spacing = [-0.1*lambda0, 0, 0.1*lambda0, 0.2*lambda0, 0.3*lambda0, 0.4*lambda0]; % spacing between directors
spacing1=spacing+0.25*lambda0;
% Number of directors and their lengths

director_lengths = [0.55*lambda0,0.5*lambda0, 0.45*lambda0, 0.4*lambda0, 0.35*lambda0,0.3*lambda0];
%
theta1 = linspace(-pi/2, pi/2, 361); % elevation angles
% theta1(181)=0.1;
phi1 = linspace(-pi, pi, 361); % azimuth angles
[phi, theta] = meshgrid(phi1, theta1);
beta=-pi/2;

deltak=pi*(1./lambda0);
%Directors
% dx1=[1.3,1.5,1.7,1.9,2.1]*0;
% dy1=[1.3,1.5,1.7,1.9,2.1]*0;
% % dz1=[1.3,1.5,1.7,1.9,2.1];
% dz1=spacing;
%Directors x-pol
a_xpol=[pi/2,0,0];
F_x1_temp=(cos(k0.*director_lengths(1)/2*cos(theta+beta))-cos(k0.*director_lengths(1)/2))./sin(theta+beta);
[F_dir_x1,xdir1_x,ydir1_x,zdir1_x] = BP_rot(phi,theta,F_x1_temp,a_xpol(1),a_xpol(2),a_xpol(3));
%%%
F_x2_temp=(cos(k0.*director_lengths(2)/2*cos(theta+beta))-cos(k0.*director_lengths(2)/2))./sin(theta+beta);
[F_x2,xdir2_x,ydir2_x,zdir2_x] = BP_rot(phi,theta,F_x2_temp,a_xpol(1),a_xpol(2),a_xpol(3));
% F_dir_x2=sqrt((xdir2_x+dx1(1)).^2+(ydir2_x+dy1(1)).^2+(zdir2_x+dz1(1)).^2)/dz1(2);
%%%
F_x3_temp=(cos(k0.*director_lengths(3)/2*cos(theta+beta))-cos(k0.*director_lengths(3)/2))./sin(theta+beta);
[F_x3,xdir3_x,ydir3_x,zdir3_x] = BP_rot(phi,theta,F_x3_temp,a_xpol(1),a_xpol(2),a_xpol(3));
% F_dir_x3=sqrt((xdir3_x+dx1(2)).^2+(ydir3_x+dy1(2)).^2+(zdir3_x+dz1(2)).^2)/dz1(3);
%%%
F_x4_temp=(cos(k0.*director_lengths(4)/2*cos(theta+beta))-cos(k0.*director_lengths(4)/2))./sin(theta+beta);
[F_x4,xdir4_x,ydir4_x,zdir4_x] = BP_rot(phi,theta,F_x4_temp,a_xpol(1),a_xpol(2),a_xpol(3));
% F_dir_x4=sqrt((xdir4_x+dx1(3)).^2+(ydir4_x+dy1(3)).^2+(zdir4_x+dz1(3)).^2)/dz1(4);
%%%
F_x5_temp=(cos(k0.*director_lengths(5)/2*cos(theta+beta))-cos(k0.*director_lengths(5)/2))./sin(theta+beta);
[F_x5,xdir5_x,ydir5_x,zdir5_x] = BP_rot(phi,theta,F_x5_temp,a_xpol(1),a_xpol(2),a_xpol(3));
% F_dir_x5=sqrt((xdir5_x+dx1(4)).^2+(ydir5_x+dy1(4)).^2+(zdir5_x+dz1(4)).^2)/dz1(5);
%%%
F_x6_temp=(cos(k0.*director_lengths(6)/2*cos(theta+beta))-cos(k0.*director_lengths(6)/2))./sin(theta+beta);
[F_x6,xdir6_x,ydir6_x,zdir6_x] = BP_rot(phi,theta,F_x6_temp,a_xpol(1),a_xpol(2),a_xpol(3));
% F_dir_x6=sqrt((xdir6_x+dx1(5)).^2+(ydir6_x+dy1(5)).^2+(zdir6_x+dz1(5)).^2)/dz1(6);
%%%
% F_director1_sum=abs(F_dir_x1).^2+abs(F_dir_x2).^2+abs(F_dir_x3).^2+abs(F_dir_x4).^2+abs(F_dir_x5).^2+abs(F_dir_x6).^2;
% % F_director1_sum=abs(F_dir_x1+F_dir_x2+F_dir_x3+F_dir_x4+F_dir_x5+F_dir_x6).^2;
% 

%y-pol
% dx2=[1.2,1.4,1.6,1.8,2,2.2]*0;
% dy2=[1.2,1.4,1.6,1.8,2,2.2]*0;
% dz2=spacing1;
% a_ypol=[0,pi/2,0];
% F_y1_temp=(cos(k0.*director_lengths(1)/2*cos(theta+beta))-cos(deltak.*director_lengths(1)/2))./sin(theta+beta);
% [F_y1,xdir1_y,ydir1_y,zdir1_y] = BP_rot(phi,theta,F_y1_temp,a_ypol(1),a_ypol(2),a_ypol(3));
% F_dir_y1=sqrt((xdir1_y+dx2(1)).^2+(ydir1_y+dy2(1)).^2+(zdir1_y+dz2(1)).^2)/dz2(1);
% %%%
% F_y2_temp=(cos(deltak.*director_lengths(2)/2*cos(theta+beta))-cos(deltak.*director_lengths(2)/2))./sin(theta+beta);
% [F_y2,xdir2_y,ydir2_y,zdir2_y] = BP_rot(phi,theta,F_y2_temp,a_ypol(1),a_ypol(2),a_ypol(3));
% F_dir_y2=sqrt((xdir2_y+dx2(2)).^2+(ydir2_y+dy2(2)).^2+(zdir2_y+dz2(2)).^2)/dz2(2);
% %%%
% F_y3_temp=(cos(deltak.*director_lengths(3)/2*cos(theta+beta))-cos(deltak.*director_lengths(3)/2))./sin(theta+beta);
% [F_y3,xdir3_y,ydir3_y,zdir3_y] = BP_rot(phi,theta,F_y3_temp,a_ypol(1),a_ypol(2),a_ypol(3));
% F_dir_y3=sqrt((xdir3_y+dx2(3)).^2+(ydir3_y+dy2(3)).^2+(zdir3_y+dz2(3)).^2)/dz2(3);
% %%%
% F_y4_temp=(cos(deltak.*director_lengths(4)/2*cos(theta+beta))-cos(deltak.*director_lengths(4)/2))./sin(theta+beta);
% [F_y4,xdir4_y,ydir4_y,zdir4_y] = BP_rot(phi,theta,F_y4_temp,a_ypol(1),a_ypol(2),a_ypol(3));
% F_dir_y4=sqrt((xdir4_y+dx2(4)).^2+(ydir4_y+dy2(4)).^2+(zdir4_y+dz2(4)).^2)/dz2(4);
% %%%
% F_y5_temp=(cos(deltak.*director_lengths(5)/2*cos(theta+beta))-cos(deltak.*director_lengths(5)/2))./sin(theta+beta);
% [F_y5,xdir5_y,ydir5_y,zdir5_y] = BP_rot(phi,theta,F_y5_temp,a_ypol(1),a_ypol(2),a_ypol(3));
% F_dir_y5=sqrt((xdir5_y+dx2(5)).^2+(ydir5_y+dy2(5)).^2+(zdir5_y+dz2(5)).^2)/dz2(5);
% %%%
% F_y6_temp=(cos(deltak.*director_lengths(6)/2*cos(theta+beta))-cos(deltak.*director_lengths(6)/2))./sin(theta+beta);
% [F_y6,xdir6_y,ydir6_y,zdir6_y] = BP_rot(phi,theta,F_y6_temp,a_ypol(1),a_ypol(2),a_ypol(3));
% F_dir_y6=sqrt((xdir6_y+dx2(6)).^2+(ydir6_y+dy2(6)).^2+(zdir6_y+dz2(6)).^2)/dz2(6);
% %%%
% F_director2_sum=abs(F_dir_y1).^2+abs(F_dir_y2).^2+abs(F_dir_y3).^2+abs(F_dir_y4).^2+abs(F_dir_y5).^2+abs(F_dir_y6).^2;




%
x=zeros(1,length(spacing));
y=x;
z=x;
Theta = linspace(-90,90,361); % Elevation angles from 0 to 180 degrees
Phi = linspace(-180, 180, 361);
[Phi1, Theta1] = meshgrid(Phi, Theta);

afactor1=arrayFm(k0,spacing,y,x,Phi,Theta,0,0);
% afactor2=arrayFm(k0,x,y,spacing,Phi,Theta,0,90);
%%%%
figure(1)
% subplot(2,3,1)
subplot(1,2,1)
% load Ant_UHF.mat
% dBdir1=BeamNorm(F_x1_temp,afactor1);
dBdir1=abs(F_x1_temp.*afactor1).^2;

x1=dBdir1.*cosd(Theta1).*cosd(Phi1);
y1=dBdir1.*cosd(Theta1).*sind(Phi1);
z1=dBdir1.*sind(Theta1);
surf(x1,y1,z1,dBdir1,'EdgeColor','flat');
xlabel('X');
ylabel('Y');
zlabel('Z');
title('Axis of Linear Array: X');
colormap turbo

subplot(1,2,2)
% load Ant_UHF.mat
% dBdir1=BeamNorm(F_x1_temp,afactor1);
dBdir2=abs(F_dir_x1.*afactor2).^2;

x2=dBdir2.*cosd(Theta1).*cosd(Phi1);
y2=dBdir2.*cosd(Theta1).*sind(Phi1);
z2=dBdir2.*sind(Theta1);
surf(x2,y2,z2,dBdir2,'EdgeColor','flat');
xlabel('X');
ylabel('Y');
zlabel('Z');
title('Axis of Linear Array: Z');
colormap turbo


subplot(2,3,4)
dB_Fsum1=abs(F_dir_x1.*F_dir_x2.*F_dir_x3.*F_dir_x4.*F_dir_x5.*F_dir_x6).^2;
% dB_Fsum1=abs(F_dir_x1).^2+abs(F_dir_x2).^2+abs(F_dir_x3).^2+abs(F_dir_x4).^2+abs(F_dir_x5).^2+abs(F_dir_x6).^2;

dB_Fsum1=dB_Fsum1./max(max(dB_Fsum1));
[dB_Fsum1,xFs1,yFs1,zFs1] = BP_rot(phi,theta,dB_Fsum1,pi/2,0,0);
% [xFs1,yFs1,zFs1]=sph2cart(phi,theta,dB_Fsum1);
surf(xFs1,yFs1,zFs1,dB_Fsum1,'EdgeColor','flat');
xlabel('X');
ylabel('Y');
zlabel('Z');
title('x-pol');
colormap turbo


subplot(2,3,2)
dBdir2=abs(F_y1).^2;
surf(xdir2_y,ydir2_y,zdir2_y+dz2(1),dBdir2,'EdgeColor','flat');
xlabel('X');
xlabel('X');
ylabel('Y');
zlabel('Z');
title('Director2');
colormap turbo

subplot(2,3,5)

dB_Fsum2=abs(F_dir_y1.*F_dir_y2.*F_dir_y3.*F_dir_y4.*F_dir_y5.*F_dir_y6).^2;
dB_Fsum2=dB_Fsum2./max(max(dB_Fsum2));
[dB_Fsum2,xFs2,yFs2,zFs2] = BP_rot(phi,theta,dB_Fsum2,0,pi/2,pi/2);
% [xFs2,yFs2,zFs2]=sph2cart(phi,theta,dB_Fsum2);
surf(xFs2,yFs2,zFs2,dB_Fsum2,'EdgeColor','flat');
xlabel('X');
ylabel('Y');
zlabel('Z');
title('y-pol');
colormap turbo

% subplot(2,3,3)
% dBboom=abs(Fboom).^2;
% [xboom,yboom,zboom]=sph2cart(phi,theta,dBboom);
% surf(xboom,yboom,zboom,dBboom,'EdgeColor','flat');
% xlabel('X');
% ylabel('Y');
% zlabel('Z');
% title('Boom');
% colormap turbo

subplot(2,3,6)
factor1=F_dir_x1.*F_dir_x2.*F_dir_x3.*F_dir_x4.*F_dir_x5.*F_dir_x6;
factor2=F_dir_y1.*F_dir_y2.*F_dir_y3.*F_dir_y4.*F_dir_y5.*F_dir_y6;

% [F_dir_x1,xdir1_x,ydir1_x,zdir1_x] = BP_rot(phi,theta,abs(factor1).^2,0,0,0);
TOTAL=factor1-factor2;
dB_Fsumtot=TOTAL;
[xFst,yFst,zFst]=sph2cart(phi,theta,dB_Fsumtot);
surf(xFs1+xFs2,yFs1+yFs2,zFs1+zFs2,dB_Fsum2+dB_Fsum1,'EdgeColor','flat');
xlabel('X');
ylabel('Y');
zlabel('Z');
title('x+y-pol');
colormap turbo

