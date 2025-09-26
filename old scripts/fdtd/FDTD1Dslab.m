% Perfect absortive conditions for a slab
% parameters
clear; clc; clear all.
N = 1200; % size of t-vector
K = 400; % size of z-vector
E = zeros(1, K);
H = zeros(1, K);
% z vector
Zmin = 0;
Zmax = 4;
z = linspace(Zmin, Zmax, K);
dz = z(2) - z(1);

% Define 3 different dielectric constants
ep1 = 1;  % Dielectric constant in the first and fourth part.
ep2 = 4; % Dielectric constant in the second part.
ep3=2;   %Dielectric constant in the third part.
% Transition index
tr1 = 200;
tr2=tr1+50;
tr3=tr1+51;
tr4=tr1+100;

% Assign dielectric constants based on the position in the z vector
ep = ones(1, K);
% vector=1:N;
% ep=interp1(1:K,ep,vector); 
%these lines is to interpolate the ep vector into the n for loop
ep(tr1:tr2) = ep2;
ep(tr3:tr4)=ep3;
mu = 1;
% plot limits
Emin = -2.5;
Emax = 2.5;
%Time parameters
v1 = 1/sqrt(ep1 * mu); %I use this 'v1' for the dt and T values, if I make 'v' a vector then it would mess up the time vector.
dt = dz/v1; % time step
% simulation parameters
v = 1./sqrt(ep * mu);
a = 1./(v1 .* mu);
b = 1./(v .* ep);

%By trial and error I found out that if I have 'a' as a constant and 'b' as
%a vector then the sim wouldn't crash, it still needs fixing.
tau = 0.01; % pause time (for plotting)
% waveform parameters
U = 20 * dt; % width
period = 20 * dt; % period
w = 2*pi/period;
% source waveform

T = (N-1) * dt; % total duration of simulation
tc = 4 * U; % time for peak
t = linspace(0, T, N) - tc; % time vector (needed for source)
source = exp(-(t/U).^2) .* cos(w*t);
ks = 100; % location of the source for "E" field

% temporary storage variables: e1, e2, h1, h2
h2=0;h1=0;e2=0;e1=0;

%Initial fourier transforms
% f2    = 1.0e9;
% NFREQ = 100;
% FREQ  = linspace(0,f2,NFREQ);
% Kfft   = exp (-1i*2*pi*dt*FREQ);
% REF = zeros(1,NFREQ);
% TRN = zeros(1,NFREQ);
% SRC = zeros(1,NFREQ);

%these lines are to calculate the reflection and transmission spectra,
%these will be uncommented until the script is corrected.

% Time-domain Simulation
figure(1)

for n = 1:N
    % subplot(3,1,1)
    
    
    plot(z, E)
    yline(1.6,'k')
    axis([Zmin Zmax Emin Emax])
    xlabel('Z')
    ylabel('Amplitude')
    title(["simulation time n = ", num2str(n)])
    patch([z(200), z(250), z(250), z(200)], [Emin, Emin, Emax, Emax], 'b', 'FaceAlpha', 0.3);
    patch([z(250), z(300), z(300), z(250)], [Emin, Emin, Emax, Emax], 'r', 'FaceAlpha', 0.3);

    E(1) = E(1)+ source(n); % source at k=ks

    % update "H" using "E"
    H = H - [diff(E), e2 - E(K)] .* a;
    
    % Reflective boundary conditions at z=0 and z=5
    % H(1) = H(2);
    % H(K) = H(K-1);
    %Im commenting the BC because I dont want to have reflection at
    %boundaries, since I want the code to produce reflection and
    %transmission spectra.
    % record "H" at the boundary
    h2 = h1; 
    h1 = H(1);
    % update "E" using "H"
    E = E - [H(1) - h2, diff(H)] .* b;
    
    % record "E" at the boundary
    e2 = e1;
    e1 = E(K);

    %Update Fourier Transforms 
    % for nf = 1 : NFREQ 
    %  REF(nf) = REF(nf) + (Kfft(nf)^n)*E(1); 
    %  TRN(nf) = TRN(nf) + (Kfft(nf)^n)*E(K); 
    %  SRC(nf) = SRC(nf) + (Kfft(nf)^n)*source(n); 
    % end 
    % 
    % subplot(3,1,2)
    % plot(FREQ, abs(REF*dt./(SRC*dt)).^2, 'b-', 'LineWidth', 1.5)
    % xlabel('Frequency (Hz)')
    % ylabel('Reflectance')
    % title('Reflectance vs Frequency')
    % grid on
    % 
    % subplot(3,1,3)
    % plot(FREQ, abs(TRN*dt./(SRC*dt)).^2, 'r-', 'LineWidth', 1.5)
    % xlabel('Frequency (Hz)')
    % ylabel('Transmittance')
    % title('Transmittance vs Frequency')
    % grid on
    pause(tau)
end
%The error I think I have is that whenever the signal goes through the slab
%it doesn't behave as expected, it's amplitude vibrates fast in a weird way
%and after it goes through all the slabs it seems like its not loosing the
%correct amplitudes in correlation with the reflected wave amplitudes of
%the slabs.

