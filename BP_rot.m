function [BP_f,xnew,ynew,znew] = BP_rot(Phi,Theta,BP_i,rx,ry,rz)
dB=abs(BP_i).^2;
% dB(isnan(dB))=0;
% xFr0=dB.*cos(Theta).*cos(Phi);
% yFr0=dB.*cos(Theta).*sin(Phi);
% zFr0=dB.*sin(Theta);
[x,y,z]=sph2cart(Phi,Theta,dB);

xyz = [x(:) y(:) z(:)];

xyznew = xyz*Rxd(rx)*Ryd(ry)*Rzd(rz);
xnew = reshape(xyznew(:,1),size(x)); 
ynew = reshape(xyznew(:,2),size(x)); 
znew = reshape(xyznew(:,3),size(x)); 

[~,~,BP_f] = cart2sph(xnew,ynew,znew);

end