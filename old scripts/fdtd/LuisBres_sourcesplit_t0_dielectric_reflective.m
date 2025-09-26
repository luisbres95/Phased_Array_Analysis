% Optical Spectra of Dielectric slab using 1D Finite Difference Time Domain (FDTD).
clear;clc;clear all.;
N = 600; % size of t-vector
K = 400; % size of z-vector
E = zeros(1, K);
H = zeros(1, K);
% z vector
Zmin = -1;
Zmax = 4;
z = linspace(Zmin, Zmax, K);
dz = z(2) - z(1);

% Define two different dielectric constants
ep1 = 1; % Dielectric constant in the first half
ep2 = 5; % Dielectric constant in the second half

% Identify the index where the transition occurs
tr = round(K / 2);

% Assign dielectric constants based on the position in the z vector
ep = ones(1, K);
ep(tr+1:tr+50) = ep2;

% plot limits
Emin = -1.5;
Emax = 1.5;
% simulation parameters
mu = 1;
v = 1/sqrt(ep1 * mu);
dt = dz/v; % time step
a = 1/(v * mu);
b = 1./(v * ep);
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
e1 = 0;
e2 = 0;
h1 = 0;
h2 = 0;


f2    = 1.0e9;
NFREQ = 100;
FREQ  = linspace(0,f2,NFREQ);
Kfft   = exp (-1i*2*pi*dt*FREQ);
REF = zeros(1,NFREQ);
TRN = zeros(1,NFREQ);
SRC = zeros(1,NFREQ);
% time-domain simulation
figure(1)
for n = 1:N
    
    plot(z, E)
    xline(1.5,'g',label='Boundary Condition of Change of Medium')
    xline(2.1203,'g')
    axis([1.2*Zmin 1.2*Zmax Emin Emax])
    title(["simulation time n = ", num2str(n)])
    E(ks) = E(ks) + source(n); % source at k=ks

    % update "H" using "E"
    H = H - [diff(E), e2 - E(K)] * a;

    % Reflective boundary conditions at z=-1 and z=4
    % H(1) = H(2);
    % H(K) = H(K-1);

    % record "H" at the boundary
    h2 = h1;
    h1 = H(1);

    % update "E" using "H"
    E = E - [H(1) - h2, diff(H)] .* b;

    % record "E" at the boundary
    e2 = e1;
    e1 = E(K);
    
    for nf = 1 : NFREQ 
     REF(nf) = REF(nf) + (Kfft(nf)^n)*E(1); 
     TRN(nf) = TRN(nf) + (Kfft(nf)^n)*E(K); 
     SRC(nf) = SRC(nf) + (Kfft(nf)^n)*source(n); 
    end 
    % subplot(2,1,1)
    % plot(z, E)
    % xline(1.5,'g',label='Boundary Condition of Change of Medium')
    % xline(2.1203,'g')
    % axis([1.2*Zmin 1.2*Zmax Emin Emax])
    % title(["simulation time n = ", num2str(n)])
    % subplot(2,1,2)
    % %Finish fourier transforms
    %  REF = REF*dt;
    %  TRN = TRN*dt;
    %  SRC = SRC*dt;
    % %Compute reflectance and transmittance
    % REF = abs(REF./SRC).^2;
    % TRN = abs(TRN./SRC).^2;
    % CON = REF + TRN;
    % plot(FREQ,REF)
    % hold on
    % plot(FREQ,TRN,'r-')
    % plot(FREQ,TRN+REF,'k-')
    % xlabel('Frequency(Hz)')
    % ylabel('Amplitude')
    % title('Impulse response of Etalon')
    % legend on
    % legend('Rx','Tx','Tx+Rx')
    % hold off
    pause(tau)
end

%Finish fourier transforms
 REF = REF*dt;
 TRN = TRN*dt;
 SRC = SRC*dt;
%Compute reflectance and transmittance
REF = abs(REF./SRC).^2;
TRN = abs(TRN./SRC).^2;
CON = REF + TRN;
figure(2)
plot(FREQ,REF)
hold on
plot(FREQ,TRN,'r-')
plot(FREQ,TRN+REF,'k-')
xlabel('Frequency(Hz)')
ylabel('Amplitude')
title('Impulse response of Etalon')
legend on
legend('Rx','Tx','Tx+Rx')
hold off
fh = figure(2);
set(fh, 'color', 'white');