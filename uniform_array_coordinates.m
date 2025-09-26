function [x, y, z, baseline_radius] = uniform_array_coordinates(num_elements, separation_distance)
    % Calculate the number of rows and columns
    rows = ceil(sqrt(num_elements));
    cols = ceil(num_elements / rows);
    
    % Initialize arrays to store x and y coordinates
    x = zeros(num_elements, 1);
    y = zeros(num_elements, 1);
    
    % Calculate coordinates
    for i = 1:num_elements
        % Calculate row and column indices
        row_index = ceil(i / cols);
        col_index = mod(i - 1, cols) + 1;
        
        % Calculate x and y coordinates
        x(i) = (col_index - 1) * separation_distance;
        y(i) = (row_index - 1) * separation_distance;
    end
    
    % Center the array at (0, 0)
    x = x - mean(x);
    y = y - mean(y);
    x = x';
    y = y';
    z = zeros(1, length(x));
    
    % Calculate the radius of the baseline
    distances = sqrt(x.^2 + y.^2);  % Euclidean distance for each element
    baseline_radius = max(distances); % The farthest distance from the origin
end
