function [X, Y, z, count] = TwoCirRandPoint(R1, MinDist1, nWant1, type1, R2, MinDist2, nWant2, type2, delta)
% TWOCIRRANDPOINT Generate random points in two concentric circles with minimum distances
% Inputs:
%   R1, R2 - Radii of inner and outer circles (R2 > R1)
%   MinDist1, MinDist2 - Minimum distances between points in each circle
%   nWant1, nWant2 - Number of desired points in each circle
%   type1, type2 - Point distribution type ('ring', 'random', or 'ringrand')
%   delta - Width of ring for 'ringrand' type
% Outputs:
%   X, Y - Coordinates of generated points
%   z - Always zeros (for compatibility)
%   count - Total number of generated points

    % Input validation
    if nargin < 9
        error('Not enough input arguments. Expected 9 parameters.');
    end
    if R2 <= R1
        error('R2 must be greater than R1');
    end
    if MinDist1 <= 0 || MinDist2 <= 0
        error('Minimum distances must be positive');
    end

    % Initialize arrays for circle 1
    X1 = zeros(1, nWant1);
    Y1 = zeros(1, nWant1);
    dist1 = MinDist1 ^ 2;
    
    % Initialize arrays for circle 2
    X2 = zeros(1, nWant2);
    Y2 = zeros(1, nWant2);
    dist2 = MinDist2 ^ 2;

    % Generate points for circle 1
    nValid = 0;
    iLoop = 0;
    maxIterations = 1e6;
    
    if strcmp(type1, 'ring')
        % Points on the ring (at radius R1 exactly)
        while nValid < nWant1 && iLoop < maxIterations
            phi1 = 2*pi*rand;
            newX1 = R1 * cos(phi1);
            newY1 = R1 * sin(phi1);
            
            % Check distance to existing points
            if all(((X1(1:nValid) - newX1).^2 + (Y1(1:nValid) - newY1).^2) >= dist1)
                nValid = nValid + 1;
                X1(nValid) = newX1;
                Y1(nValid) = newY1;
            end
            iLoop = iLoop + 1;
        end
        
    elseif strcmp(type1, 'random')
        % Points randomly distributed within circle
        while nValid < nWant1 && iLoop < maxIterations
            phi1 = 2*pi*rand;
            r1 = sqrt(rand) * R1;  % sqrt for uniform distribution in area
            newX1 = r1 * cos(phi1);
            newY1 = r1 * sin(phi1);
            
            if all(((X1(1:nValid) - newX1).^2 + (Y1(1:nValid) - newY1).^2) >= dist1)
                nValid = nValid + 1;
                X1(nValid) = newX1;
                Y1(nValid) = newY1;
            end
            iLoop = iLoop + 1;
        end
    else
        error('Invalid type1. Use ''ring'' or ''random''.');
    end

    % Generate points for circle 2
    nValid2 = 0;
    iLoop2 = 0;
    
    if strcmp(type2, 'ringrand')
        % Points in a ring between R2-delta and R2
        while nValid2 < nWant2 && iLoop2 < maxIterations
            phi2 = 2*pi*rand;
            r2 = (R2 - delta) + delta * rand;  % Uniform in [R2-delta, R2]
            newX2 = r2 * cos(phi2);
            newY2 = r2 * sin(phi2);
            
            if all(((X2(1:nValid2) - newX2).^2 + (Y2(1:nValid2) - newY2).^2) >= dist2)
                nValid2 = nValid2 + 1;
                X2(nValid2) = newX2;
                Y2(nValid2) = newY2;
            end
            iLoop2 = iLoop2 + 1;
        end
        
    elseif strcmp(type2, 'random')
        % Points randomly distributed between R1 and R2
        while nValid2 < nWant2 && iLoop2 < maxIterations
            phi2 = 2*pi*rand;
            r2 = R1 + (R2 - R1) * sqrt(rand);  % sqrt for uniform distribution in area
            newX2 = r2 * cos(phi2);
            newY2 = r2 * sin(phi2);
            
            if all(((X2(1:nValid2) - newX2).^2 + (Y2(1:nValid2) - newY2).^2) >= dist2)
                nValid2 = nValid2 + 1;
                X2(nValid2) = newX2;
                Y2(nValid2) = newY2;
            end
            iLoop2 = iLoop2 + 1;
        end
    else
        error('Invalid type2. Use ''ringrand'' or ''random''.');
    end

    % Combine points
    X = [X1(1:nValid), X2(1:nValid2)];
    Y = [Y1(1:nValid), Y2(1:nValid2)];
    z = zeros(1, length(X));
    count = nValid + nValid2;

    % Verify minimum distances
    verifyMinDistances(X, Y, X1, Y1, X2, Y2, MinDist1, MinDist2);
    
    % Warning if not all points were generated
    if nValid < nWant1
        warning('Only generated %d of %d requested points for circle 1', nValid, nWant1);
    end
    if nValid2 < nWant2
        warning('Only generated %d of %d requested points for circle 2', nValid2, nWant2);
    end
end

function verifyMinDistances(X, Y, X1, Y1, X2, Y2, MinDist1, MinDist2)
    % Verify distances between points in circle 1
    if ~isempty(X1)
        D1 = pdist([X1(:), Y1(:)]);
        if any(D1 < MinDist1)
            error('Some points in circle 1 are closer than MinDist1');
        end
    end
    
    % Verify distances between points in circle 2
    if ~isempty(X2)
        D2 = pdist([X2(:), Y2(:)]);
        if any(D2 < MinDist2)
            error('Some points in circle 2 are closer than MinDist2');
        end
    end
    
    % Verify distances between points from different circles
    if ~isempty(X1) && ~isempty(X2)
        Dcross = pdist2([X1(:), Y1(:)], [X2(:), Y2(:)]);
        minCrossDist = min(MinDist1, MinDist2);
        if any(Dcross(:) < minCrossDist)
            error('Some points between circles are closer than the minimum distance');
        end
    end
    
    disp('All minimum distance requirements satisfied');
end



% function [X,Y,z,count] = TwoCirRandPoint(R1,MinDist1,nWant1,type1,R2,MinDist2,nWant2,type2,delta)
% 
% X1=zeros(1,nWant1);
% Y1=zeros(1,nWant1);
% dist1=MinDist1 ^ 2;      
% 
% X2=zeros(1,nWant2);
% Y2=zeros(1,nWant2);
% dist2=MinDist2 ^ 2;
% 
% iLoop=1;                % Security break to yoid infinite loop
% nValid=0;
% 
% if strcmp(type1, 'ring')
%     while nValid < nWant1 && iLoop < 1e6
%       phi1=2*pi*rand;
%       r1=1;
%       newX1 = R1*r1*cos(phi1);
%       newY1= R1*r1*sin(phi1);
%       if all(((X1(1:nValid) - newX1).^2 + (Y1(1:nValid) - newY1).^2) >= dist1)
%         % Success: The new point does not touch existing points:
%         nValid    = nValid + 1;  % Append this point
%         X1(nValid) = newX1;
%         Y1(nValid) = newY1;
%       end
%       iLoop = iLoop + 1;
%     end
% 
% elseif strcmp(type1, 'random')
%     while nValid < nWant1 && iLoop < 1e6
%       phi1=2*pi*rand;
%       r1=rand;
%       newX1 = R1*r1*cos(phi1);
%       newY1= R1*r1*sin(phi1);
%       if all(((X1(1:nValid) - newX1).^2 + (Y1(1:nValid) - newY1).^2) >= dist1)
%         % Success: The new point does not touch existing points:
%         nValid    = nValid + 1;  % Append this point
%         X1(nValid) = newX1;
%         Y1(nValid) = newY1;
%       end
%       iLoop = iLoop + 1;
%     end
% 
% 
% end
% %r = a + (b-a).*rand(N,1)
% 
% nValid1=0;
% iLoop1=1;
% 
% if strcmp(type2, 'ringrand')
%     while nValid1 < nWant2 && iLoop1 < 1e6
%         phi2=2*pi*rand;
%         r2=randomBand(R2-delta, R2);
%         % newX2 =(R1+(R2-R1)*r2)*cos(phi2);
%         newX2 =r2*cos(phi2);
%         % newY2 =(R1+(R2-R1)*r2)*sin(phi2);
%         newY2 =r2*sin(phi2);
% 
%       if all(((X2(1:nValid1) - newX2).^2 + (Y2(1:nValid1) - newY2).^2) >= dist2)
% 
%         % Success: The new point does not touch existing points:
%         nValid1    = nValid1 + 1;  % Append this point
%         X2(nValid1) = newX2;
%         Y2(nValid1) = newY2;
%       end
%       iLoop1 = iLoop1 + 1;
%     end    
% elseif strcmp(type2, 'random')
%     while nValid1 < nWant2 && iLoop1 < 1e6
%         phi2=2*pi*rand;
%         r2=rand;
%         newX2 =(R1+(R2-R1)*r2)*cos(phi2);
%         newY2 =(R1+(R2-R1)*r2)*sin(phi2);
% 
%       if all(((X2(1:nValid1) - newX2).^2 + (Y2(1:nValid1) - newY2).^2) >= dist2)
% 
%         % Success: The new point does not touch existing points:
%         nValid1    = nValid1 + 1;  % Append this point
%         X2(nValid1) = newX2;
%         Y2(nValid1) = newY2;
%       end
%       iLoop1 = iLoop1 + 1;
%     end  
% end
% 
% 
% 
% X=[X1,X2];
% Y=[Y1,Y2];
% z=zeros(1,length(X));
% count=nValid+nValid1;
% 
% 
% 
% % Calculate pairwise distances
% D = sqrt(bsxfun(@minus, X, X.') .^ 2 + bsxfun(@minus, Y, Y.') .^ 2);
% 
% % Create a logical mask to exclude diagonal elements
% non_diag_mask = ~eye(size(D));
% 
% % Check if all non-diagonal distances are greater than or equal to MinDist1
% if all(D(non_diag_mask) >= MinDist1)
%     disp('All points are at least MinDist1 apart.');
% else
%     error('Some points are closer than MinDist1.');
% end
% 
% 
% end