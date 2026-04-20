@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH post billing SPR item value help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define view entity ZVH_IPD_POSTING_BILL_ITEM_SPR
  as select from ZVH_IPD_POSTING_BILL_ITEM
  //association [1] to ZHIMS_I_IPD_POSTBILL_HD as _head on $projection.admid = _head.adm_id
  //                                                    and $projection.patientid = _head.patient_id
{

      @EndUserText.label: 'Admission Id'
      @UI.selectionField: [{ position: 10 }]
      @UI.fieldGroup: [{ position: 10, label: 'Admission Id' }]
      @UI.identification: [{ position: 10 }]
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_IPD_POSTING_BILL_HD', entity.element: 'adm_id', useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key admid,
  key patientid,
      @EndUserText.label: 'SPR No'
  key subbillno,
      @UI.hidden: true
  key subbillitemno,
      @UI.hidden: true
      subbilltype,
      @EndUserText.label: 'SPR Date'
      @UI.selectionField: [{ position: 20 }]
      @UI.fieldGroup: [{ position: 10, label: 'SPR Date' }]
      @UI.identification: [{ position: 20 }]
      zdate
      //    _head
}
where
  subbilltype = 'SPRE'
//and _head.adm_id = admid
