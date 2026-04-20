@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption for Incident Investigation'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZINCIDENT_C_INVEST
  provider contract transactional_query
  as projection on ZINCIDENT_I_INVEST
{
      @UI.hidden: true
  key Zuid,
      Name,
      Zdate,
      Ztime,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      NoHarm,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Nearmiss,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Adverse,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Sentinel,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Clinical,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Security,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Personal,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Radiation,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Violence,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Medication,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Vehicle,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Equipment,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Fire,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Dietary,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      OtherIncident,
      Specify,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Needle,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Design,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      InadequateSuper,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Environment,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      InadequateLack,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Failure,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      LackAppropriate,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Improper,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      LackExp,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      InadequateFunction,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      PersonalFactor,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      InadequateMain,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Poor,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      InadequateSafety,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      PoorLack,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      InadequateSpace,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Unforeseeable,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      OtherEnvi,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      OtherSpecify,
      Ospecify,
      RootCause,
      Corrective,
      Name1,
      Desig1,
      Name2,
      Desig2,
      Name3,
      Desig3,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
      contentDispositionPreference: #INLINE }
      Attachment,
      @Semantics.mimeType: true
      Mimetype,
      Filename,
      Zlcllastchanged,
      Zlastchanged
}
