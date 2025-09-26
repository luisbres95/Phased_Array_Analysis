function norm_patt = arrayFm(k,x,y,z,phi,theta,Az_Elec,El_Elec)
%Array Factor calculation function

%Input parameters
%k: wave number
%x,y,z: cartesian coordinates of array
%phi,theta: horizontal and vertical angular vectors [degrees]
%Az_Elec: Electronic Azimuthal Steering Angle
%El_Elec: Electronic Elevation Steering Angle
%A_w: Amplitude weights

%Output parameters
%norm_patt: Normalized power pattern with respect to maximum of array
%factor

% Define the desired beam steering direction
% Compute phase shifts for beam steering
phase_shifts = exp(-1j*k*(x * cosd(El_Elec) * cosd(Az_Elec) ...
                    + y * cosd(El_Elec) * sind(Az_Elec)...
                    + z * sind(El_Elec)));
% Combine amplitude tapering and phase shifts
% (assuming amplitude_taper is passed as input or predefined)
% Define the array factor function
array_factor = @(theta, phi) sum(phase_shifts.*exp(1j*k*(x*cosd(theta)*cosd(phi) ...
                            + y * cosd(theta) * sind(phi) + z * sind(theta))));

% Compute the 3D beam pattern
AF = zeros(length(theta), length(phi));
for i = 1:length(theta)
    for j = 1:length(phi)
        AF(i, j) =array_factor(theta(i), phi(j));
    end
end

% Compute the power pattern (squared magnitude)
power_pattern = abs(AF).^2;

% Normalize the power pattern by the maximum magnitude of the array factor
max_AF_U = max(max(abs(AF)));
norm_patt = power_pattern/max_AF_U;



end

