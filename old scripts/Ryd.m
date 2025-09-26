function M = Ryd(th)
% y rotation matrix
% angle is in DEGREES
% ccw rotation looking down at rotation axis up out of page
c = cos(th);
s = sin(th);
M = [ c  0  s;
      0  1  0;
     -s  0  c];
end