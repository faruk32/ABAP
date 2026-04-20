@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View ZHIMS_I_IPD_POSTBILL_SPR'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_POSTBILL_SPR as projection on ZHIMS_I_IPD_POSTBILL_SPR
{
         @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_IPD_POSTING_BILL_ITEM_SPR', entity.element: 'patientid',
       additionalBinding: [
                               {localElement: 'sprno', element: 'subbillno', usage: #FILTER_AND_RESULT}]}]
  key patientid,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_IPD_POSTING_BILL_ITEM_SPR', entity.element: 'admid',
       additionalBinding: [
                               {localElement: 'sprno', element: 'subbillno', usage: #FILTER_AND_RESULT}]}]
  key adm_id,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_IPD_POSTING_BILL_ITEM_SPR', entity.element: 'subbillno', useForValidation: true,
      additionalBinding: [
                               {localElement: 'adm_id', element: 'admid', usage: #FILTER},
                               {localElement: 'patientid', element: 'patientid', usage: #FILTER},
                               {localElement: 'zdate', element: 'zdate', usage: #RESULT},
                               {localElement: 'slno', element: 'subbillitemno', usage: #RESULT} ]
      } ]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key sprno,
      @EndUserText.label: 'SPR Date'
  key zdate,
      @EndUserText.label: 'SPR Item No.'
  key slno,

      bedno,
      bedtyp,
      payer,
      payeruhid,
      payerdes,
      quan_field,
      matnr,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_SER_IPD', entity.element: 'MaterialDescription',
       additionalBinding: [
                                 {localElement: 'matnr', element: 'Material', usage: #RESULT},
                                 {localElement: 'matgrp', element: 'ProductGroup', usage: #RESULT} ]
       } ]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    sarvpackage,
    matgrp,
    form,
    @Semantics.quantity.unitOfMeasure: 'quan_field'
    zqty,
    cuky_field,
    @Semantics.amount.currencyCode: 'cuky_field'
    charge,
    @Semantics.amount.currencyCode: 'cuky_field'
    amt,
    cancle,
    cancel_rsn,
    calremarks,
    remark,
    boolean,
    apprv,
    display,
    zadd,
    zcreatedby,
    zcreatedat,
    zchngdby,
    zlcllastchanged,
    zlastchanged,
    /* Associations */
    _HDR : redirected to parent ZHIMS_C_IPD_POSTBILL_SPR_HD,
    _ROOT : redirected to ZHIMS_C_IPD_POSTBILL_HD
}
