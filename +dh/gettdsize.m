%  REC = dhfun(DH.GETTDSIZE, FID);
%
%  Get number of records in the TD01 dataset of the file
%
%  arguments:
%
%  FID - file identifier returned by open function
%
%  REC - variable to store number of records

%
%  See also: dh.createtd, dh.writetd, dh.readtd, dh.gettdsize
function rec = gettdsize(fid)

filename = get_filename(fid);
rec = h5info(filename, '/TD01').Dataspace.Size;
