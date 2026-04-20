@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View Of Surgical Checklist'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZSURG_C_CHECKLIST
  provider contract transactional_query
  as projection on ZSURG_I_CHECKLIST
{
  key Zuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE_PAT', element: 'PatientId' },
              useForValidation: true
                                  }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      zpatient_id,
      Name,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zpain_screening_vh', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      predata,
      Zdate,
      Ztime,
      Zage,
      Zgender,
      Nconsultant,
      Uhid_no,
      Inp_No,
      Nprocedure,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Identity_Ok,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Site_Ok,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Procedure_Ok,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Consent_Ok,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Site_Marked,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Anesthesia_Check,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Pulse_Oximeter,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Allergy,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Difficult_Airway,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Blood_Loss_Risk,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Iv_Access_Planned,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Blood_Reserved,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Implant_Available,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Special_Equipment,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Imaging_Available,
      Nurse_Signature,
      Anesthetist_Signature,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Team_Introduced,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Correct_Patient,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Correct_Site,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Correct_Procedure,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Antibiotic_Given,
      Antibiotic_Name,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Surgeon_Review,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Has_Sterlity,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Issue_Concenrn,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Anthesia_Review,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Procedure_Recorded,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Instrument_Count_Ok,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Specimen_Labelled,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Equipment_Problems,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_SHIFT_CHANGE', element: 'text' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Recovery_Concerns,
      Recovery_Concernsdtl,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
      contentDispositionPreference: #INLINE }
      Attachment,
      @Semantics.mimeType: true
      Mimetype,
      Filename,
      Zlcllastchanged,
      Zlastchanged,
      Sintime,
      Touttime,
      Souttime,
      Nurse_signature_t,
      Anesthetist_signature_t,
      Nurse_signature_s,
      Anesthetist_signature_s,
      Surgeon_signature_s
}
