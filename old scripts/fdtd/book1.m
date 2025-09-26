clear; clc; clear all.
% This program demonstrates a one−dimensional FDTD s imulat ion .
% The problem geometry i s composed of two PEC p l a t e s extending to
% infinity in y, and z dimensions, parallel to each other with 1 meter
% separation . The space between the PEC plates is filled with air.
% A sheet of current source paralle to the PEC plates is placed
% at the center of the problem space. The current source excites fields
% in the problem space due to a z−directed current density Jz,
% which has a Gaussian waveform in time .
% Define intial constants
eps_0 = 8.854187817e-12; % permittivity of free space
mu_0 = 4*pi*1e-7; % permeability of free space
c =1/sqrt(mu_0* eps_0 ) ; % speed of light

% Define problem geometry and parameters
domain_size = 1; % 1D problem spacelength in meters
dx = 1e-3; % cell size in meters
dt = 3e-12; % duration of time step in seconds
number_of_time_steps = 2000; % number of iterations
nx = round ( domain_size / dx ) ; % number of cells in 1D problem space
sourceposition = 0.5 ; % position of the current source Jz

% Initialize field and material arrays
Ceze = zeros ( nx +1 , 1 ) ;
Cezhy = zeros ( nx +1 , 1 ) ;
Cezj = zeros ( nx +1 , 1 ) ;
Ez = zeros ( nx +1 , 1 ) ;
Jz = zeros ( nx +1 , 1 ) ;
eps_r_z = ones ( nx +1 , 1 ) ; % free space
eps_r_z(600:700)=4;
sigma_e_z = zeros ( nx +1 , 1 ) ; % free space
Chyh = zeros ( nx , 1 ) ;
Chyez = zeros ( nx , 1 ) ;
Chym = zeros ( nx , 1 ) ;
Hy = zeros ( nx , 1 ) ;
My = zeros ( nx , 1 ) ;
mu_r_y =ones (nx,1); % free space
sigma_m_y = zeros ( nx , 1 ) ; % free space


%Calculate FDTD updating coefficients
Ceze = ( 2 * eps_r_z * eps_0 - dt * sigma_e_z ) ./ ( 2 * eps_r_z * eps_0 + dt * sigma_e_z ) ;
Cezhy = ( 2 * dt / dx )./ ( 2 * eps_r_z * eps_0 + dt * sigma_e_z ) ;

Cezj = (-2 * dt )./ ( 2 * eps_r_z * eps_0 + dt * sigma_e_z ) ;
Chyh = ( 2 * mu_r_y * mu_0 - dt * sigma_m_y )./ ( 2 * mu_r_y * mu_0 + dt * sigma_m_y ) ;

Chyez = ( 2 * dt / dx )./ ( 2 * mu_r_y * mu_0 + dt * sigma_m_y ) ;
Chym = (-2 * dt )/ ( 2 * mu_r_y * mu_0 + dt * sigma_m_y ) ;

% Define the Gaussian source waveform
period = 100* dt; % period
w = 2*pi/period;
time = dt * [ 0 : number_of_time_steps -1 ].' ;
Jz_waveform = cos(w*time).*exp(-( (time-2e-10)/5e-11 ).^2 ) ;
source_position_index = round( nx* sourceposition / domain_size )+1;
% Subroutine to initialize plotting
% subroutine used to initialize 1D plot
Ez_positions = ( 0 : nx ) * dx ;
Hy_positions = ((0:nx-1)+0.5)* dx ;
v = [0 -0.1 -0.1; 0 -0.1 0.1 ; 0 0.1 0.1 ; 0 0.1 -0.1; 1 -0.1 -0.1; 1 -0.1 0.1 ; 1 0.1 0.1 ; 1 0.1 -0.1 ] ;
f = [1 2 3 4; 5 6 7 8];
axis ( [ 0 1 -0.2 0.2 -0.2 0.2 ] ) ;
lez = line ( Ez_positions , Ez *0 , Ez , 'color' , 'b' , 'LineWidth' , 1.5 ) ;
lhy = line ( Hy_positions,377* Hy , Hy*0 , 'color' , 'r' ,'LineWidth' , 1.5 , 'Linestyle' ,'-') ;
set(gca,'FontSize',12,'FontWeight','bold') ;
axis square ;
legend('E_{ z }','H_{y}\times 377' ,'Location','NorthEast' ) ;
xlabel('x [m]') ;
ylabel('[A/m]') ;
zlabel('[V/m]') ;
grid on ;
p = patch ('vertices',v,'faces',f,'facecolor','g','facealpha',0.2) ;
text(0,1,1.1,'PEC','horizontalalignment','center','fontweight','bold');
text(1,1,1.1,'PEC','horizontalalignment','center','fontweight','bold');


% FDTD loop
for time_step = 1: number_of_time_steps
% Update J z f o r the cur r ent t ime s t ep
Jz( source_position_index ) = Jz_waveform ( time_step ) ;

% Update magnetic field
Hy(1:nx)=Chyh(1:nx).*Hy(1:nx)+Chyez(1:nx).*(diff(Ez(1:nx+1)))+Chym(1:nx).'.*My(1:nx);


% Update electric field
Ez(2:nx)=Ceze(2:nx).*Ez(2:nx)+Cezhy(2:nx).*(Hy(2:nx)-Hy(1:nx-1))+Cezj(2:nx).*Jz(2:nx);

Ez(1)= 0; % Apply PEC boundary condi t ion at x = 0 m
Ez(nx+1) = 0; % Apply PEC boundary condi t ion at x = 1 m
% Subroutine to plot the current state of the fields
% subroutine used to plot 1D transient fields
delete(lez) ;
delete(lhy) ;
lez=line(Ez_positions,Ez*0,Ez,'Color','b','LineWidth',1.5) ;
lhy=line(Hy_positions,377*Hy,Hy*0,'Color','r','LineWidth',1.5,'linestyle','-' ) ;
ts=num2str(time_step);
ti=num2str(dt*time_step*1e9) ;
title(['time step=' ts ', time = ' ti ' ns' ] ) ;
drawnow ;
end

