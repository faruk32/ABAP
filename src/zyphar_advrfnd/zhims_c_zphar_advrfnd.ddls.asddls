@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View: Pharmacy Advance Refund'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_ZPHAR_ADVRFND
  provider contract transactional_query
  as projection on ZHIMS_I_ZPHAR_ADVRFND
{
@Consumption.valueHelpDefinition: [{ entity:{name : 'ZHIMS_I_ZPHAR_ADV_RCPT', element: 'ZpatientId'},
      additionalBinding: [{ localElement: 'ZadvRfndNo', element: 'BillNo', usage: #FILTER },
                          { localElement: 'ZpatientName' ,element:'concatenated_name', usage: #FILTER_AND_RESULT  },
                          { localElement: 'NetAmount', element: 'RecptAmt', usage: #FILTER_AND_RESULT  },
                          { localElement: 'Cuky', element: 'Cuky', usage: #FILTER_AND_RESULT  },
                          { localElement: 'ZpatientId', element: 'ZpatientId', usage: #FILTER_AND_RESULT  }
      ] }]
  key ZpatientId,
  key ZadvRfndNo,                  
      ZpatientName,
      Zdate,
      Ztime,  
      @Semantics.amount.currencyCode: 'Cuky'
      NetAmount,
      @Semantics.currencyCode: true
      Cuky, 
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged,
      _Currency
}

