function M = Rzd(th)
% z rotation matrix
% angle is in DEGREES
% ccw rotation looking down at rotation axis up out of page
c = cos(th);
s = sin(th);
M = [ c  -s  0;
      s   c  0;
      0   0  1];
end