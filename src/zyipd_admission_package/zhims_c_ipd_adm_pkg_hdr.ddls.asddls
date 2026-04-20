@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'projection view for ipd adm pkg'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_IPD_ADM_PKG_HDR
  provider contract transactional_query
  as projection on ZHIMS_I_IPD_ADM_PKG_HDR
{
  key zuuid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
//      @Consumption.valueHelpDefinition: [{entity: { name: 'ZHIMS_I_IPD_ADM', element: 'adm_id' },
//      additionalBinding: [
//      { localElement: 'patient_id', element: 'patient_id', usage: #RESULT }]}]
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EMR_PAITENT_ADM', element: 'AdmissionId' }, useForValidation: true ,
      additionalBinding: [
      { localElement: 'patient_id', element: 'customerid', usage: #RESULT }]}]
  key adm_id,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EMR_PAITENT_ADM', element: 'customerid' }, useForValidation: true,
      additionalBinding: [{ localElement: 'patient_id', element: 'AdmissionId', usage: #FILTER }]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key patient_id,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_BILLHEAD_HIERARCHY_HD', element: 'Matdes' },

            additionalBinding: [
            { localElement: 'dbillfrom', element: 'Vfrom', usage: #RESULT },
            { localElement: 'dbillto', element: 'Vto', usage: #RESULT  },
            { localElement: 'pack_amount', element: 'Netprice', usage: #RESULT  },
            { localElement: 'cuky', element: 'CukyField', usage: #RESULT  },
            { localElement: 'admpack_dtl', element: 'matdes_dtl', usage: #RESULT  },
            { localElement: 'noday_stay', element: 'Nodaysstay', usage: #RESULT  }
             ],
       useForValidation: true}

      ]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      @EndUserText.label: 'IPD Package'
      //      @UI.hidden: true
  key admpack,
      //      @Search.defaultSearchElement: true
      //      @Search.fuzzinessThreshold: 0.7
      //      @Search.ranking: #HIGH
      //      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_BILLHEAD_HIERARCHY_HD', element: 'matdes_dtl' },
      //
      //            additionalBinding: [
      //            { localElement: 'dbillfrom', element: 'Vfrom', usage: #RESULT },
      //            { localElement: 'dbillto', element: 'Vto', usage: #RESULT  },
      //            { localElement: 'pack_amount', element: 'Netprice', usage: #RESULT  },
      //            { localElement: 'cuky', element: 'CukyField', usage: #RESULT  },
      //            { localElement: 'admpack', element: 'matdes', usage: #RESULT  },
      //            { localElement: 'noday_stay', element: 'Nodaysstay', usage: #RESULT  }
      //             ],
      //       useForValidation: true}
      //
      //      ]
      //      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      //      @EndUserText.label: 'IPD Package'
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_TYPEOF_IPD', entity.element: 'value_low' },{useForValidation: true}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      typeof,
      @EndUserText.label: 'IPD Package Description'
      admpack_dtl,
      @EndUserText.label: 'Days Stay'
      noday_stay,
      @Semantics.amount.currencyCode: 'cuky'
      pack_amount,
      @UI.hidden: true
      @Semantics.amount.currencyCode: 'cuky'
      sertax,
      surgery,
      @UI.hidden: true
      cuky,
      validfrom,
      validto,
      dbillfrom,
      dbillto,
      @UI.hidden: true
      @Semantics.user.createdBy: true
      zcreatedby,
      @UI.hidden: true
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @UI.hidden: true
      @Semantics.user.lastChangedBy: true
      zchangedby,
      @UI.hidden: true
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @UI.hidden: true
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      /* Associations */
      _dt     : redirected to composition child ZHIMS_C_IPD_ADM_PKG_DT,
      _srv    : redirected to composition child ZHIMS_C_IPD_PKG_SRV,
      _subhdr : redirected to composition child ZHIMS_C_IPD_BILL_SUB,
      _role   : redirected to composition child ZHIMS_C_IPD_ADM_PKG_ROLE
}
