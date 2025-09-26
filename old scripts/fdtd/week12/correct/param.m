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
% plot limits
Emin = -1.5;
Emax = 1.5;
% simulation parameters
mu = 1;
ep = 1;
v = 1/sqrt(ep * mu);
dt = dz/v; % time step
a = 1/(v * mu);
b = 1/(v * ep);
tau = 0.01; % pause time (for plotting)