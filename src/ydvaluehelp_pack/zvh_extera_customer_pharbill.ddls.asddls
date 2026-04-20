@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'value help Pharmacy External Customer'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
define view entity ZVH_EXTERA_CUSTOMER_PHARBILL
  as select from ZHIMS_I_PHAR_BILL
{
      @UI.hidden: true
  key ZpatientId,
      @UI.hidden: true
  key ZpharBillNo,
      @UI.hidden: true
  key AdmId,
      @UI.hidden: true
  key Stlocation,
      @UI.hidden: true
      ZcustStatus,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      PatName,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @EndUserText.label: 'Mobile No.'
      @UI.lineItem: [{position: 20, label: 'Mobile No.', importance: #HIGH } ]
      @UI.selectionField: [{ position: 20 }]
      @UI.fieldGroup: [{ position: 20, label: 'Mobile No.' }]
      @UI.identification: [{ position: 20 }]
      mobile,
      pincode,
      address,
      _drugItem,
      _drugItemIPD
}
where
      ZcustStatus = 'EXT PATIEN'
  and PatName     is not initial
  and mobile      is not initial
