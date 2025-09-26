function [x, y, z] = coordsYArray(num_elements, d_sep)
    % CREATEYARRAY Generates coordinates for a Y-shaped array on xy plane
    %   [x, y, z] = createYArray(num_elements, d_sep)
    %
    %   Inputs:
    %       num_elements - TOTAL number of elements in the array (including center)
    %       d_sep - Separation distance between elements
    %
    %   Outputs:
    %       x, y, z - Coordinates of array elements (z is all zeros)

    % Validate inputs
    if num_elements < 1
        error('Number of elements must be at least 1');
    end
    
    % Calculate number of elements per arm (excluding center)
    % Total elements = 1 (center) + 3 * arm_elements
    % So arm_elements = floor((num_elements - 1) / 3)
    arm_elements = floor((num_elements - 1) / 3);
    remaining_elements = mod(num_elements - 1, 3);
    
    % Create central element (origin)
    x_center = 0;
    y_center = 0;
    
    % Initialize arrays
    x = x_center;
    y = y_center;
    
    % Angles for the three arms (120° apart)
    angles = [0, 120, 240]; % in degrees
    
    % Add elements to each arm
    for arm = 1:3
        % Determine how many elements to add to this arm
        if arm <= remaining_elements
            this_arm_elements = arm_elements + 1;
        else
            this_arm_elements = arm_elements;
        end
        
        % Calculate positions for this arm
        if this_arm_elements > 0
            arm_lengths = (1:this_arm_elements) * d_sep;
            x_arm = arm_lengths * sind(angles(arm));
            y_arm = arm_lengths * cosd(angles(arm));
            
            % Append to main arrays
            x = [x, x_arm];
            y = [y, y_arm];
        end
    end
    
    % Ensure we have exactly num_elements (in case of rounding)
    if length(x) > num_elements
        x = x(1:num_elements);
        y = y(1:num_elements);
    end
    
    z = zeros(size(x));
end