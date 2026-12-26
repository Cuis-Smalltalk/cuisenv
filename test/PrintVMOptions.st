[
	StdIOWriteStream stdout nextPutAll: 'Hello from ', SystemVersion current versionString; newLine.
	Smalltalk vmOptionsDo: [ :option :index |
		StdIOWriteStream stdout nextPutAll: '<', option, '>' ].
	StdIOWriteStream stdout newLine.
	Smalltalk quitPrimitive: 0 ] fork
