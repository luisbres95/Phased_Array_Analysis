% Perfect absorptive conditions for a slab
% parameters
clear; clc; clear all.
N = 1200; % size of t-vector
K = 400; % size of z-vector
E = zeros(1, K);
H = zeros(1, K);
e0=8.854e-12;
mu0=4*pi*10^-7;
% z vector
Zmin = 0;
Zmax = 4;
z = linspace(Zmin, Zmax, K);
dz = z(2) - z(1);
% Define 3 different dielectric constants
ep1 = 1;  % Dielectric constant in the first and fourth part.
ep2 = 4; % Dielectric constant in the second part.
ep3 = 2; % Dielectric constant in the third part.
% Transition index
tr1 = 200;
tr2 = tr1 + 50;
tr3 = tr1 + 51;
tr4 = tr1 + 100;
% Assign dielectric constants based on the position in the z vector
ep = ones(1, K);
ep(tr1:tr2) = ep2;
ep(tr3:tr4) = ep3;
% plot limits
Emin = -5;
Emax = 5;
% simulation parameters
mu = 1;
v = 1./sqrt(ep * mu);
% dt = dz/v1; % time step
dt=0.01;
% a = 1./(v .* mu);
% b = 1./(v .* ep);
a=dt./(ep.*dz);
b=dt./(mu.*dz);

tau = 0.001; % pause time (for plotting)
% waveform parameters
U = 20 * dt; % width
period = 20 * dt; % period
w = 2*pi/period;
% source waveform
T = (N-1) * dt; % total duration of simulation
tc = 4 * U; % time for peak
t = linspace(0, T, N) - tc; % time vector (needed for source)
% .*cos(w*t)
source = exp(-(t/U).^2).*cos(w*t);
ks = 100; % location of the source for "E" field
% temporary storage variables: e1, e2, h1, h2
h2 = 0; h1 = 0; e2 = 0; e1 = 0;

%Initial fourier transforms
f2    = 1.0e9;
NFREQ = 100;
FREQ  = linspace(0,f2,NFREQ);
Kfft   = exp (-1i*2*pi*dt*FREQ);
REF = zeros(1,NFREQ);
TRN = zeros(1,NFREQ);
SRC = zeros(1,NFREQ);

% % Fourier Transform
% frequencies = linspace(0, 1 / (2 * dt), K);
% RF_spec=zeros(1,K);
% TR_spec=zeros(1,K);

% Time-domain Simulation
figure(1)
for n = 1:N
    %Plot routine
    subplot(3,1,1)
    plot(z, E)
    yline(1.6, 'k')
    axis([Zmin Zmax Emin Emax])
    xlabel('Z')
    grid
    ylabel('Amplitude')
    title(["simulation time n = ", num2str(n)])
    patch([z(200), z(250), z(250), z(200)], [Emin, Emin, Emax, Emax], 'b', 'FaceAlpha', 0.3);
    patch([z(250), z(300), z(300), z(250)], [Emin, Emin, Emax, Emax], 'r', 'FaceAlpha', 0.3);
    subplot(3,1,2)
    plot(FREQ, abs(REF*dt./(SRC*dt)).^2./max(abs(REF*dt./(SRC*dt)).^2), 'b-', 'LineWidth', 1.5)
    xlabel('Frequency (Hz)')
    ylabel('Reflectance')
    title('Reflectance vs Frequency')
    grid
    subplot(3,1,3)
    plot(FREQ, abs(TRN*dt./(SRC*dt)).^2./max(abs(TRN*dt./(SRC*dt)).^2), 'r-', 'LineWidth', 1.5)
    xlabel('Frequency (Hz)')
    ylabel('Transmittance')
    title('Transmittance vs Frequency')
    grid
    %Initial source
    E(1) = E(1) + source(n); % source at k=ks
    % update "H" using "E"
    for k = 1:K-1
        H(k) = H(k) - (E(k+1) - E(k)) * b;
    end
    H(K) = H(K) - (e2 - E(K)) * b; %a(K)
    % record "H" at the boundary
    h2 = h1;
    h1 = H(1);
    % update "E" using "H"
    for k = 2:K
        E(k) = E(k) - (H(k) - H(k-1)) * a(k);
    end
    E(1) = E(1) - (H(1) - h2) * a(1); %b(1)
    % record "E" at the boundary
    e2 = e1;
    e1 = E(K);
    %Update Fourier Transforms 
    for nf = 1 : NFREQ 
     REF(nf) = REF(nf) + (Kfft(nf)^n)*E(1); 
     TRN(nf) = TRN(nf) + (Kfft(nf)^n)*E(K); 
     SRC(nf) = SRC(nf) + (Kfft(nf)^n)*source(n); 
    end 
    
    pause(tau)
end

