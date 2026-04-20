@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for patient information'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
define view entity zvh_pat_info
  as select from ZHIMS_I_PATIENT_REG
{
      @UI.hidden: true
  key zpatient_id,
      @ObjectModel.text.element: [ 'zfname' ]
      @UI.lineItem: [{position: 10, label: 'UHID', importance: #HIGH } ]
      @UI.selectionField: [{ position: 10 }]
      @EndUserText.label: 'UHID'
      @UI.fieldGroup: [{ position: 10, label: 'UHID' }]
      @UI.identification: [{ position: 10 }]
      customerid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'First Name'
      zfname,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Middle Name'
      zmname,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Last Name'
      zlname,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Mobile No.'
      @UI.lineItem: [{position: 20, label: 'Mobile No.', importance: #HIGH } ]
      @UI.selectionField: [{ position: 20 }]
      @UI.fieldGroup: [{ position: 20, label: 'Mobile No.' }]
      @UI.identification: [{ position: 20 }]
      zmob,
      zgender,
      zstr_adr,
      zlocality,
      zcity,
      @UI.hidden: true
      zvalid_from,
      @UI.hidden: true
      dats_add_days(zvalid_from, 365, 'FAIL' ) as valid,
      @UI.hidden: true
      zvalid_to

}
where
  customerid is not initial
