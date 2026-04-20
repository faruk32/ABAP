@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pharmacy Receipt Header'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_ZPHAR_RCPT
  provider contract transactional_query
  as projection on ZHIMS_I_zphar_rcpt
  //  composition [1..*] of ZHIMS_I_zphar_rcpt_itm as _RCPT_ITM
{
        @Search.defaultSearchElement: true
        @Search.fuzzinessThreshold: 0.7
        @Search.ranking: #HIGH
        @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_PHAR_RCPT', element: 'ZpharBillNo' },
        additionalBinding: [{ localElement: 'ZpatientId', element: 'ZpatientId', usage: #RESULT },
                            { localElement: 'Zfname', element: 'PATFNAME', usage: #RESULT },
                            { localElement: 'Zmname', element: 'PATMNAME', usage: #RESULT },
                            { localElement: 'Zlname', element: 'PATLNAME', usage: #RESULT }
        //                    { localElement: 'TotalDueAmt', element: 'ZnetAmt', usage: #RESULT }
        //                    { localElement: 'ZpatientId', element: 'ZpatientId', usage: #RESULT }
                            ] } ]
        @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key   BillNo,

  key   ZpatientId,
  key   Rcptno,
        PAT_NAME,
        @ObjectModel.text.element: [  'ZFNAME' ]
        Zfname,
        Zmname,
        Zlname,
        @UI.hidden: true
        ZpharNo,
        Zdate,
        Ztime,
        @Semantics.amount.currencyCode: 'cuky'
        TotalDueAmt,
        @Semantics.amount.currencyCode: 'cuky'
        RecptAmt,
        @UI.multiLineText: true
        ZrevslResn,
        @Consumption.valueHelpDefinition: [{ entity.name: 'zvh_cust_status', entity.element: 'value_low', distinctValues: true,useForValidation: true }]
        @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
        @EndUserText.label: 'Customer Status'
        @Search.defaultSearchElement: true
        @Search.fuzzinessThreshold: 0.7
        @Search.ranking: #HIGH
        Customerstatus,
        Cuky,
        @Semantics.largeObject:{ mimeType: 'rcpt_mtype', fileName: 'rcpt_filename',

        contentDispositionPreference: #INLINE }
        rcpt_attachment, // Pharmacy Receipt Print
        @Semantics.mimeType: true
        rcpt_mtype,
        rcpt_filename,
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
        /* Associations */
        _rcpt_itm : redirected to composition child ZHIMS_C_ZPHAR_RCPT_ITM
        //      _RCPT_ITM: redirected to composition child ZHIMS_C_ZPHAR_RCPT_ITM
        // _association_name // Make association public
}
where
  Customerstatus != 'IPD PATIEN'
