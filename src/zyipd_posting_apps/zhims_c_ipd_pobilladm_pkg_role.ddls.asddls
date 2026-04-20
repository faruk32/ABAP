@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for ZIPD_ADM_ROLE'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_POBILLADM_PKG_ROLE
  as projection on ZHIMS_I_IPD_POBILLADM_PKG_ROLE
{
  key zuuid,
  key adm_id,
  key patient_id,
  key admpack,
  key itemno,
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' },
      additionalBinding: [{ localElement: 'doctorid' , element: 'DoctorId' , usage: #RESULT  }] }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      hosdoc,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_ROLE_PLAY', entity.element: 'text' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      rolepl,
      doctorid,
      @Consumption.valueHelpDefinition: [{entity: { name: 'I_CURRENCY', element: 'Currency'}, useForValidation: true }]
      cuky_field,
      @Semantics.amount.currencyCode: 'cuky_field'
      fees,
      cancel_rsn,
      remarks,
      cancel,
      candt,
      cancelby,
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged,
      _hdr  : redirected to parent ZHIMS_C_IPD_POBILLADM_PKG_HDR,
      _root : redirected to ZHIMS_C_IPD_POBILL_HD_PACKAGE
}
