@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View: Pharmacy Refund Item'
@Metadata.ignorePropagatedAnnotations: true
@Search.searchable: true
@Metadata.allowExtensions: true

define view entity ZHIMS_C_ZPHAR_RFND_ITEM_PRJ
  as projection on ZHIMS_I_zphar_rfnd_item
{

        @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key   ItemNo,
        //  key   RefundBill,
  key   Zrefund,
  key   ZrfndBillNo,
        @Search.defaultSearchElement: true
        ZpatientId,

        @Semantics.amount.currencyCode: 'Cuky'
        Amount,
        @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PHAR_RFND_DRUG', element: 'DrugBatch' },
        additionalBinding: [
                  { localElement: 'ZrfndBillNo', element: 'ZpharBillNo', usage: #FILTER},
                  { localElement: 'MaxRfndQty', element: 'Zqty', usage: #RESULT  },
                  { localElement: 'Batch', element: 'Batch', usage: #RESULT  },
                  { localElement: 'Disc', element: 'ZdiscPer', usage: #RESULT  },
                  { localElement: 'Cuky', element: 'CukyField', usage: #RESULT  },
                  { localElement: 'UnitField', element: 'QuanField', usage: #RESULT  },
                  { localElement: 'ExpDate', element: 'ExpDt', usage: #RESULT  },
                  { localElement: 'Zrate', element: 'Zrate', usage: #RESULT  }]}]
        @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
        Drug,
        DRUGDES,
        Batch,

        ExpDate,
        @Semantics.amount.currencyCode: 'Cuky'
        Zrate,
        UnitField,
        @Semantics.quantity.unitOfMeasure: 'UnitField'
        MaxRfndQty,
        @Semantics.quantity.unitOfMeasure: 'UnitField'
        RfndQty,
        @Semantics.quantity.unitOfMeasure: 'UnitField'
        alrdy_rfnd_qty,
        Disc,
        Cuky,
//        @Consumption.derivationActionConfirmation: 'Are you sure you want to approve this Sales Order?'
        stdrefundno,
        hiderefund,
        refundststus,
        @Semantics.user.createdBy: true
        Zcreatedby,
        @Semantics.systemDateTime.createdAt: true
        Zcreatedat,
        @Semantics.user.lastChangedBy: true
        Zchngdby,
        @Semantics.systemDateTime.localInstanceLastChangedAt: true
        Zlcllastchanged,
        @Semantics.systemDateTime.lastChangedAt: true
        Zlastchanged,
        @Search.defaultSearchElement: true
        _phar_rfnd_hdr : redirected to parent ZHIMS_C_ZPHAR_RFND_PRJ


 
}
