@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH post billing PHR item value help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZVH_IPD_POSTING_BILL_ITEM_PHR
  as select from ZVH_IPD_POSTING_BILL_ITEM
{
      @EndUserText.label: 'Admission Id'
      @UI.selectionField: [{ position: 10 }]
      @UI.fieldGroup: [{ position: 10, label: 'Admission Id' }]
      @UI.identification: [{ position: 10 }]
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_IPD_POSTING_BILL_HD', entity.element: 'adm_id', useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key admid,
  key patientid,
      @EndUserText.label: 'Pharmacy Bill No'
  key subbillno,
      @UI.hidden: true
  key subbillitemno,
      @UI.hidden: true
      'KLIP' as stlocation,
      @UI.hidden: true
      subbilltype,
      @EndUserText.label: 'Pharmacy Bill Date'
      @UI.selectionField: [{ position: 20 }]
      @UI.fieldGroup: [{ position: 10, label: 'Pharmacy Bill Date' }]
      @UI.identification: [{ position: 20 }]
      zdate
}
where
  subbilltype = 'PHAR'
