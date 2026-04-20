@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View For EMR CLABSI PREVENT'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_EMR_CLABSI_PREVENT
  provider contract transactional_query
  as projection on ZHIMS_I_EMR_CLABSI_PREVENT
{
  key zuuid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_ADM_INFO_V2', element: 'AdmId' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @UI.selectionField: [{ position: 10 }]
  key admissionid,
      patient_id,
      patient_name,
      age,
      sex,
      consultant,
      zdate,
      ztime,
      dateinsert,
      shiftinsert,
      no_days,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           }]
      surg_hand,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           }]
      maimal_barrier,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           }]
      chlor_skin,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           }]
      proper_site,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           }]
      proper_drap,
      docname,
      number_attempts,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'Filename',
        contentDispositionPreference: #INLINE }
      attachment,
      @Semantics.mimeType: true
      mimetype,
      filename,
      zcreatedby,
      zcreatedat,
      zchangedby,
      zlcllastchanged,
      zlastchanged,

      _MainBundle : redirected to composition child ZHIMS_C_EMR_CLABSI_MAIN_BUND
}
