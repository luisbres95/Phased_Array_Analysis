function [deg_ints,amp_ints] = MLSLinter(ML,SL)
% Define the data points for the first trace

x = 1:length(ML);  % common x values for both traces
y1 = ML;               % y values for the first trace (Example: sin curve)

% Define the data points for the second trace
y2 = SL;               % y values for the second trace (Example: cos curve)

% Compute the difference between the two traces
diff_y = y1 - y2;

% Find the index of the closest value where the difference is zero
[~, closest_idx] = min(abs(diff_y));

% Retrieve the closest x and y values
x_closest = x(closest_idx);
y_closest1 = y1(closest_idx); % y value from trace 1
y_closest2 = y2(closest_idx); % y value from trace 2 (should be same or very close to y_closest1)

deg_ints=90-x_closest;

% Calculate the corresponding y-values at the intersection points
amp_ints = (y_closest1 + y_closest2) / 2;  % or y2, as they should be the same at the intersection




end