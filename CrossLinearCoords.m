function [x,y,z] = CrossLinearCoords(num_elements,d_sep)
% Crossed linear Array with exactly num_elements total points

% Split between x and y
nx = ceil(num_elements/2);   % number on x-axis
ny = floor(num_elements/2);  % number on y-axis

% Linear Array along x-axis
xclin = linspace(-(nx-1)/2, (nx-1)/2, nx) * d_sep;
yclin = zeros(1, nx);

% Linear Array along y-axis
ylin_cross = linspace(-(ny-1)/2, (ny-1)/2, ny) * d_sep;
xlin_cross = zeros(1, ny);

% Combine both arrays
x = [xclin, xlin_cross];
y = [yclin, ylin_cross];
z = zeros(1, num_elements);  % exactly num_elements long

end
