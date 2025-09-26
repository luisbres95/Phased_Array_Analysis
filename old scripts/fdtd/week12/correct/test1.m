% same as "test6.m" but with PML boundary conditions at k=1 and k=K
% parameters
N = 1200; % size of t-vector
K = 400; % size of z-vector
E = zeros(1,K);
H = zeros(1,K);
% z vector
Zmin = -1;
Zmax = 4;
z = linspace(Zmin, Zmax, K);
dz = z(2) - z(1);

% Define two different dielectric constants
ep1 = 1; % Dielectric constant in the first half
ep2 = 10; % Dielectric constant in the second half

% Identify the index where the transition occurs
transition_index = round(K / 2);

% Assign dielectric constants based on the position in the z vector
ep = ones(1, K);
ep(transition_index+1:end) = ep2;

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

% time-domain simulation
figure(1)
for n = 1:N
    plot(z, E)
    axis([1.2*Zmin 1.2*Zmax Emin Emax])
    title(["simulation time n = ", num2str(n)])

    E(ks) = E(ks) + source(n); % source at k=ks
    % update "H" using "E"
    H = H - [diff(E), e2 - E(K)] * a;
    % Reflective boundary at z = -1
    H(1) = H(1) - a * (E(1) - e1); %If first boundary to be non-absorptive, comment this line
    % record "H" at the boundary
    h2 = h1;
    h1 = H(1);
    % update "E" using "H"
    E = E - [H(1) - h2, diff(H)] .* b;

    % record "E" at the boundary
    e2 = e1;
    e1 = E(K);
    E(K)=0; 
    pause(tau)
end
