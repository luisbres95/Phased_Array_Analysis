function [BP_f,xnew,ynew,znew] = BP_rotd(Phi,Theta,BP_i,rx,ry,rz)
dB=abs(BP_i).^2;

[x,y,z]=sph2cart(Phi,Theta,dB);

xyz = [x(:) y(:) z(:)];

xyznew = xyz*Rxdd(rx)*Rydd(ry)*Rzdd(rz);
xnew = reshape(xyznew(:,1),size(x)); 
ynew = reshape(xyznew(:,2),size(x)); 
znew = reshape(xyznew(:,3),size(x)); 

[~,~,BP_f] = cart2sph(xnew,ynew,znew);

end