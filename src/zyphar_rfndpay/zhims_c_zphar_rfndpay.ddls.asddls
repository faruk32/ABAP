@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj Root View: Pharmacy Refund Payout'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_zphar_rfndpay
  provider contract transactional_query
  as projection on ZHIMS_I_zphar_rfndpay
{

      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Consumption.valueHelpDefinition: [{ entity:{name : 'ZHIMS_C_PATIENT_REG', element: 'customerid'},
      additionalBinding: [{ localElement: 'Zfname', element: 'zfname', usage: #RESULT  },
                          { localElement: 'Zmname', element: 'zmname', usage: #RESULT  },
                          { localElement: 'Zlname', element: 'zlname', usage: #RESULT  } ] }]
  key ZpatientId,
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @Consumption.valueHelpDefinition: [{ entity:{name : 'ZHIMS_C_ZPHAR_RFND_PRJ', element: 'zrfndBillNo'},
      additionalBinding: [{ localElement: 'Amount',      element: 'Amount',      usage: #RESULT  },
                          { localElement: 'Cuky',        element: 'Cuky',        usage: #RESULT  },
                          { localElement: 'ZpaymntMode', element: 'ZpaymntMode', usage: #RESULT  },
                          { localElement: 'Zbank',       element: 'Zbank',       usage: #RESULT  },
                          { localElement: 'ZtranDate',   element: 'ZtranDate',   usage: #RESULT  },
                          { localElement: 'ChequeDdNo',  element: 'ChequeDdNo',  usage: #RESULT  } ] }]
  key ZrfndBillNo,
  key ZrfndPayNo,
      Zfname,
      Zmname,
      Zlname,
      Zdate,
      Ztime,
      Zrefund,
      @Semantics.amount.currencyCode: 'Cuky'
      Amount,
      ZpaymntMode,
      ChequeDdNo,
      ZtranDate,
      Zbank,

      ZrevslResn,
      @Semantics.currencyCode: true
      Cuky,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _phar_rfndpay_item : redirected to composition child ZHIMS_C_zphar_rfndpay_item
}
