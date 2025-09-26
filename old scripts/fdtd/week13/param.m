% parameter file
N = 400; % size of t-vector
I = 200; % size of x-vector
J = 300; % size of y-vector
% field initiation
Ez = zeros(I,J);
Hx = zeros(I,J);
Hy = zeros(I,J);
% simulation parameters
a = 1/sqrt(2);
b = a;
tau = 0.1; % pause time (for plotting) 