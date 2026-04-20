@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for OPD Refund'
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_OPD_REFUND
  provider contract transactional_query
  as projection on ZHIMS_I_OPD_REFUND
{
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZHIMS_I_OPD_BILL', element: 'opd_bill' },
            additionalBinding: [
      //            { localElement: 'Zbillno', element: 'opd_bill', usage: #RESULT  },
                                { localElement: 'zpatientid' ,element:'patient_id', usage: #RESULT  },
                                { localElement: 'Zamount' ,element:'net_amount', usage: #RESULT  },
                                { localElement: 'Zcukyfield', element: 'cuky_field', usage: #RESULT  }
            ]
      }]
  key Zbillno,
  key Zrefundno,
      zpatientid,
      zpatientname,
      Zdate,
      Ztime,
      //      @ObjectModel.foreignKey.association: '_Currency'
      //      @UI.hidden: true
      Zcukyfield,
      @Semantics.amount.currencyCode : 'Zcukyfield'
      Zamount,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZIPD_PAYTYPE', element: 'text' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zpaymentmode,
      Chequeno,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_BANKDETAILS', element: 'BankInternalID' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Zbank,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged,
      _Currency,
      _item : redirected to composition child ZHIMS_C_OPD_REFUND_ITEM


}
