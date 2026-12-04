"
Constructs and provides standardized UML data type packages containing common primitive and structured types such as Date, DateTime, Decimal, and UUID. Serves as a canonical type source for class diagrams.
"
Class {
	#name : 'OPUmlCommonTypesFactory',
	#superclass : 'Object',
	#category : 'OpenPonk-ClassEditor-Plugin',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'Plugin'
}

{ #category : 'traversal' }
OPUmlCommonTypesFactory class >> collectAllElementsFrom: anElement into: anIdentitySet [

	(anElement isKindOf: OPUMLMetaElement) ifFalse: [ ^ self ].
	(anIdentitySet includes: anElement) ifTrue: [ ^ self ].
	anIdentitySet add: anElement.
	anIdentitySet addAll: anElement allOwnedElements
]

{ #category : 'accessing' }
OPUmlCommonTypesFactory class >> commonTypesPackageName [
	^ 'CommonTypes'
]

{ #category : 'cleaning' }
OPUmlCommonTypesFactory class >> removeUnusedTypesFrom: aRootModel [

	| commonPkg allElements usedTypes canonicalNames typesToRemove |
	((aRootModel isKindOf: OPUMLMetaElement) and: [ aRootModel oclIsKindOf: #Package ]) ifFalse: [ ^ self ].
	commonPkg := aRootModel nestedPackages detect: [ :each | each name = self commonTypesPackageName ] ifNone: [ ^ self ].

	allElements := IdentitySet new.
	self collectAllElementsFrom: aRootModel into: allElements.

	usedTypes := ((allElements select: [ :each | each oclIsKindOf: #TypedElement ]) collect: #type thenSelect: #isNotNil)
		             asIdentitySet.

	canonicalNames := self typeNames asSet.
	typesToRemove := commonPkg ownedTypes select: [ :each |
		                 (each oclIsKindOf: #DataType) and: [
			                 (canonicalNames includes: each name) not and: [ (usedTypes includes: each) not ] ] ].

	typesToRemove do: [ :eachType | commonPkg packagedElements remove: eachType ]
]

{ #category : 'accessing' }
OPUmlCommonTypesFactory class >> typeNames [
	^ #(
		"Temporal"
		'Date' 'DateTime' 'DateAndTime' 'Time' 'Timestamp' 'Duration'
		"Numeric"
		'Decimal' 'Float' 'Double' 'Long' 'Number'
		"Character & Large Text"
		'Char' 'Text' 'Clob'
		"Binary"
		'Byte' 'ByteArray' 'Blob'
		"Web, Identifiers & Network"
		'UUID' 'URI' 'URL' 'Email'
		"Structured"
		'JSON' 'XML'
	)
]

{ #category : 'factory' }
OPUmlCommonTypesFactory >> commonTypesPackage [
	| package |
	package := OPUMLPackage new.
	package name: self class commonTypesPackageName.
	self class typeNames do: [ :typeName |
		| dataType |
		dataType := OPUMLDataType new.
		dataType name: typeName.
		package packagedElements add: dataType ].
	^ package
]
