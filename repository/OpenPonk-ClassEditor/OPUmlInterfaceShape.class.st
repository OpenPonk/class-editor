"
Diagram shape for a UML Interface, rendering the <<interface>> keyword with optional attribute and operation compartments.
"
Class {
	#name : 'OPUmlInterfaceShape',
	#superclass : 'OPUmlClassShape',
	#category : 'OpenPonk-ClassEditor-DiagramElements',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'DiagramElements'
}

{ #category : 'accessing' }
OPUmlInterfaceShape >> minimumExportVersion [

	^ 3
]

{ #category : 'rendering' }
OPUmlInterfaceShape >> stereotypesLabelClass [

	^ OPUmlInterfaceStereotypeLabel
]
