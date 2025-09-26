function [x,y] = pseudoPoints(nWant1,R1,MinDist1,X0,Y0)

X=zeros(1,nWant1);
Y=zeros(1,nWant1);

dist1=MinDist1 ^ 2;      
iLoop=1;               
nValid=0;

while nValid < nWant1 && iLoop < 1e6
  phi1=2*pi*rand;
  r1=rand;
  
  newX1 = R1*r1*cos(phi1);
  newY1= R1*r1*sin(phi1);
  if all(((X(1:nValid) - newX1).^2 + (Y(1:nValid) - newY1).^2) >= dist1) &&...
           all(((X0 - newX1).^2 + (Y0 - newY1).^2) >= dist1)
    nValid    = nValid + 1;  % Append this point
    X(nValid) = newX1;
    Y(nValid) = newY1;
  end
  iLoop = iLoop + 1;
end


x=[X0,X];
y=[Y0,Y];


% Calculate pairwise distances
D = sqrt(bsxfun(@minus, x, x.') .^ 2 + bsxfun(@minus, y, y.') .^ 2);

% Create a logical mask to exclude diagonal elements
non_diag_mask = ~eye(size(D));

% Check if all non-diagonal distances are greater than or equal to MinDist1
if all(D(non_diag_mask) >= MinDist1)
    disp('All points are at least MinDist1 apart.');
else
    error('Some points are closer than MinDist1.');
end



end