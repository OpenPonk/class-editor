"
ViewModel for a UML Interface, exposing its attributes, operations, generalizations, and Magritte descriptions.
"
Class {
	#name : 'OPUmlInterfaceViewModel',
	#superclass : 'OPUmlClassifierViewModel',
	#category : 'OpenPonk-ClassEditor-ViewModels',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'ViewModels'
}

{ #category : 'accessing' }
OPUmlInterfaceViewModel class >> modelClass [

	^ OPUMLInterface
]

{ #category : 'accessing' }
OPUmlInterfaceViewModel >> childrenModels [

	^ Array streamContents: [ :stream |
			  stream nextPutAll: self model ownedAttributes.
			  stream nextPutAll: self model ownedOperations.
			  stream nextPutAll: super childrenModels ]
]

{ #category : 'forms' }
OPUmlInterfaceViewModel >> descriptionStereotype [

	<magritteDescription>
	^ self descriptionStereotypeContent
]

{ #category : 'accessing' }
OPUmlInterfaceViewModel >> icon [

	^ OPUmlIcons interfaceIcon
]

{ #category : 'accessing' }
OPUmlInterfaceViewModel >> modelClassName [

	^ 'Interface'
]
