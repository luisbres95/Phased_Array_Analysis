function M = Rxd(th)
% x rotation matrix
% angle is in DEGREES
% ccw rotation looking down at rotation axis up out of page
c = cos(th);
s = sin(th);
M = [ 1  0  0;
      0  c -s;
      0  s  c];
end