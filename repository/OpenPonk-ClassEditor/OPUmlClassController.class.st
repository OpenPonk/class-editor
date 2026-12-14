"
I am the controller for UML Classes. I manage canvas rendering, handle association and generalization creation adornments, and coordinate with ViewModels for property updates.
"
Class {
	#name : 'OPUmlClassController',
	#superclass : 'OPUmlClassifierController',
	#category : 'OpenPonk-ClassEditor-Controllers',
	#package : 'OpenPonk-ClassEditor',
	#tag : 'Controllers'
}

{ #category : 'construction' }
OPUmlClassController class >> diagramElementClass [

	^ OPUmlClassShape
]

{ #category : 'accessing' }
OPUmlClassController class >> viewModelClass [
	^ OPUmlClassViewModel
]

{ #category : 'connecting' }
OPUmlClassController >> canBeSourceFor: aController [

	^ (aController isKindOf: OPUmlGeneralizationController) or: [
			  (aController isKindOf: OPUmlInterfaceRealizationController) or: [
				  (super canBeSourceFor: aController) or: [ aController isKindOf: OPUmlExtensionController ] ] ]
]

{ #category : 'connecting' }
OPUmlClassController >> canBeTargetFor: aController [

	^ (aController isKindOf: OPUmlAttributeController) or: [
			  (aController isKindOf: OPUmlOperationController) or: [
					  (aController isKindOf: OPUmlAssociationController) or: [
							  (aController isKindOf: OPUmlExtensionController) or: [
									  (aController isKindOf: OPUmlGeneralizationController) and: [
										  aController source ~= self and: [ aController source isNil or: [ aController source isKindOf: self class ] ] ] ] ] ] ]
]

{ #category : 'figures' }
OPUmlClassController >> createAdornmentsBy: builder [

	self
		createAttributeAdornmentBy: builder;
		createAssociationAdornmentBy: builder;
		createGeneralizationAdornmentBy: builder
]

{ #category : 'figures' }
OPUmlClassController >> createAssociationAdornmentBy: builder [

	builder addIconShape: OPUmlRoassalIconFactory directedAssociationAdornmentIcon action: [
			| tool |
			tool := OPConnectionCreationTool new
				        palette: self diagramController editor palette;
				        factory: [ OPUmlAssociationController new ].
			self diagramController editor palette selectTool: tool.
			tool selectedControllers: { self } ]
]

{ #category : 'adornments' }
OPUmlClassController >> createAttributeAdornmentBy: builder [

	builder addIconShape: OPUmlRoassalIconFactory attributeAdornmentIcon action: [
			| creationToolInstance |
			creationToolInstance := OPNodeCreationTool new
				                        palette: self diagramController editor palette;
				                        factory: [ OPUmlAttributeController new ].
			self diagramController editor palette selectTool: creationToolInstance.
			creationToolInstance whenCreated: [ :attributeCtrl |
					attributeCtrl modelChanged.
					attributeCtrl diagramController ifNotNil: [ :owningDiagramCtrl |
						owningDiagramCtrl form ifNotNil: [ :form | form focusFirstInput ] ] ].
			creationToolInstance selectedControllers: { self } ]
]

{ #category : 'figures' }
OPUmlClassController >> createGeneralizationAdornmentBy: builder [

	builder addIconShape: OPUmlRoassalIconFactory generalizationAdornmentIcon action: [
			| tool |
			tool := OPConnectionCreationTool new
				        palette: self diagramController editor palette;
				        factory: [ OPUmlGeneralizationController new ].
			self diagramController editor palette selectTool: tool.
			tool selectedControllers: { self } ]
]
