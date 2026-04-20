@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View: IPD F Bill: Bill Head Details'
//@Metadata.ignorePropagatedAnnotations: true
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true

define view entity ZHIMS_C_ZBILL_HEAD_ITEM
  as projection on ZHIMS_I_ZBILL_HEAD_ITEM
{
  key PatientId,
  key IpdBill,
  key ItmNo,
      @Consumption.valueHelpDefinition: [{label: 'IPD Package', entity: { name: 'ZHIMS_I_IPD_ADM_PKG_HDR', element: 'admpack' }, distinctValues: true,
      useForValidation: true
      //            additionalBinding: [
      //            { localElement: 'Amount', element: 'pack_amount', usage: #RESULT },
      //            { localElement: 'Cuky', element: 'cuky', usage: #RESULT },
      //            { localElement: 'BillHead', element: '', usage: #RESULT }
      //            ]
      }]
      @EndUserText.label: 'IPD Package'
      IpdPack,
      @Consumption.valueHelpDefinition: [{label: 'Bill Head', entity: { name: 'ZI_ZBILL_HEAD_TY', element: 'Billhead' }, distinctValues: true,
      useForValidation: true,
      additionalBinding: [{ localElement: 'BillSubhead', element: 'Billsubhead', usage: #FILTER }]
      }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @UI.textArrangement: #TEXT_ONLY
      @ObjectModel.sort.enabled: true

      BillHead,
      @Consumption.valueHelpDefinition: [{label: 'Bill Subhead', entity: { name: 'ZI_ZBILL_HEAD_TY', element: 'Billsubhead' }, distinctValues: true,
      useForValidation: true,
      additionalBinding: [{ localElement: 'BillHead', element: 'Billhead', usage: #FILTER_AND_RESULT }]
      }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @UI.textArrangement: #TEXT_ONLY
      BillSubhead,
      @Semantics.amount.currencyCode: 'Cuky'
      Amount,
      @UI.hidden: true
      PackageLimit,
      @UI.hidden: true
      Limit,
      DiscountPer,
      @Semantics.amount.currencyCode: 'Cuky'
      DiscountRs,
      @Semantics.amount.currencyCode: 'Cuky'
      NetAmount,
      @Consumption.filter.defaultValue: 'INR'
      //      @Consumption.defaultValue: 'INR'
      Cuky,
      ServiceCharge,
      Zcreatedby,
      Zchngdby,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _FBILL_HDR : redirected to parent ZHIMS_C_ZIPD_FBILL_HDR
}

where
  Amount is not initial
