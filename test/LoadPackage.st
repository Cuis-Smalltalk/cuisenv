[
	Feature require: 'OSProcess'.
	StdIOWriteStream stdout nextPutAll: 'OSProcess loaded'; newLine.
	Smalltalk quitPrimitive: 0 ] fork
