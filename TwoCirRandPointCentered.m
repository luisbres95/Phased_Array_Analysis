function [X,Y,z,count] = TwoCirRandPointCentered(R1,MinDist1,nWant1,type1,R2,MinDist2,nWant2,type2,delta,X0,Y0)

X1=zeros(1,nWant1);
Y1=zeros(1,nWant1);
dist1=MinDist1 ^ 2;      

X2=zeros(1,nWant2);
Y2=zeros(1,nWant2);
dist2=MinDist2 ^ 2;

iLoop=1;                % Security break to yoid infinite loop
nValid=0;

if strcmp(type1, 'ring')
    while nValid < nWant1 && iLoop < 1e6
      phi1=2*pi*rand;
      r1=1;
      newX1 = R1*r1*cos(phi1);
      newY1= R1*r1*sin(phi1);
      if all(((X1(1:nValid) - newX1).^2 + (Y1(1:nValid) - newY1).^2) >= dist1)
        % Success: The new point does not touch existing points:
        nValid    = nValid + 1;  % Append this point
        X1(nValid) = newX1;
        Y1(nValid) = newY1;
      end
      iLoop = iLoop + 1;
    end
    
elseif strcmp(type1, 'random')
    while nValid < nWant1 && iLoop < 1e6
      phi1=2*pi*rand;
      r1=rand;
      newX1 = R1*r1*cos(phi1);
      newY1= R1*r1*sin(phi1);
      if all(((X1(1:nValid) - newX1).^2 + (Y1(1:nValid) - newY1).^2) >= dist1)
        % Success: The new point does not touch existing points:
        nValid    = nValid + 1;  % Append this point
        X1(nValid) = newX1;
        Y1(nValid) = newY1;
      end
      iLoop = iLoop + 1;
    end
    
    
end
%r = a + (b-a).*rand(N,1)

nValid1=0;
iLoop1=1;

if strcmp(type2, 'ringrand')
    while nValid1 < nWant2 && iLoop1 < 1e6
        phi2=2*pi*rand;
        r2=randomBand(R2-delta, R2);
        % newX2 =(R1+(R2-R1)*r2)*cos(phi2);
        newX2 =r2*cos(phi2);
        % newY2 =(R1+(R2-R1)*r2)*sin(phi2);
        newY2 =r2*sin(phi2);
    
      if all(((X2(1:nValid1) - newX2).^2 + (Y2(1:nValid1) - newY2).^2) >= dist2)
              
        % Success: The new point does not touch existing points:
        nValid1    = nValid1 + 1;  % Append this point
        X2(nValid1) = newX2;
        Y2(nValid1) = newY2;
      end
      iLoop1 = iLoop1 + 1;
    end
    
elseif strcmp(type2, 'ring')
    while nValid1 < nWant2 && iLoop1 < 1e6
        phi2=2*pi*rand;
        r2=1;
        newX2 =(R1+(R2-R1)*r2)*cos(phi2);
        newY2 =(R1+(R2-R1)*r2)*sin(phi2);
    
      if all(((X2(1:nValid1) - newX2).^2 + (Y2(1:nValid1) - newY2).^2) >= dist2)
              
        % Success: The new point does not touch existing points:
        nValid1    = nValid1 + 1;  % Append this point
        X2(nValid1) = newX2;
        Y2(nValid1) = newY2;
      end
      iLoop1 = iLoop1 + 1;
    end  
end



X=[X0,X1,X2];
Y=[Y0,Y1,Y2];
z=zeros(1,length(X));


count=nValid+nValid1;

% Calculate pairwise distances
D = sqrt(bsxfun(@minus, X, X.') .^ 2 + bsxfun(@minus, Y, Y.') .^ 2);

% Create a logical mask to exclude diagonal elements
non_diag_mask = ~eye(size(D));

% Check if all non-diagonal distances are greater than or equal to MinDist1
if all(D(non_diag_mask) >= MinDist1)
    disp('All points are at least MinDist1 apart.');
else
    error('Some points are closer than MinDist1.');
end

end