@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'projection view for ipd adm pkg'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity ZHIMS_C_IPD_POBILLADM_PKG_HDR
  as projection on ZHIMS_I_IPD_POBILLADM_PKG_HDR
{
@UI.hidden: true
  key zuuid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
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
  key admpack,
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
      _dt     : redirected to composition child ZHIMS_C_IPD_POBILLADM_PKG_DT,
      _srv    : redirected to composition child ZHIMS_C_IPD_POBILLADM_PKG_SRV,
      _subhdr : redirected to composition child ZHIMS_C_IPD_POBILLADM_PKG_SUB,
      _role   : redirected to composition child ZHIMS_C_IPD_POBILLADM_PKG_ROLE,
      _ROOT   : redirected to parent ZHIMS_C_IPD_POBILL_HD_PACKAGE
}
