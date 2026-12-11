%  [TIME,TRIALNO,STIMNO,RES1,RES2] = dhfun(DH.READTD, FID, RBEG, REND);
%
%  Read contents of the TD01 dataset in the file
%
%  arguments:
%
%  FID - file identifier returned by open function
%  RBEG,REND - range of record numbers to read. Records from
%              RBEG to REND will be read inclusively.
%
%  TIME - variable to store 'time' field of TD01 records
%  TRIALNO - variable to store 'TrialNo' field of TD01 records
%  STIMNO - variable to store 'StimNo' field of TD01 records
%  RES1 - variable to store 'reserved1' field of TD01 records
%  RES2 - variable to store 'reserved2' field of TD01 records
%
%  See also: dh.createtd, dh.writetd, dh.readtd, dh.gettdsize
function [time, trialno, stimno, res1, res2] = readtd(fid, rbeg, rend)

filename = get_filename(fid);

switch nargin
    case 1
        td = h5read(filename, '/TD01');
    case 3
        td = h5read(filename, '/TD01', rbeg, rend-rbeg+1);
    otherwise
        error('Wrong number of input arguments. Should be 1 or 3')
end

time = double(td.time);
trialno = int32(td.TrialNo);
stimno = int32(td.StimNo);
res1 = uint32(td.reserved1);
res2 = uint32(td.reserved2);
