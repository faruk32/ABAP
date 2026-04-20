@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZHIMS_I_IPD_POSTBILL_SURG_PRO'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_POSTBILL_SURG_PRO
  as projection on ZHIMS_I_IPD_POSTBILL_SURG_PRO
{
  key admid,
      @UI.hidden: true
  key patientid,
  key itemno,
  key sydate,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_IPD_SURGERY', entity.element: 'text' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      surgery,
      zcreatedby,
      zcreatedat,
      zchngdby,
      zlcllastchanged,
      zlastchanged,
      _HDR  : redirected to parent ZHIMS_C_IPD_PROBILL_SURG_DTLS,
      _ROOT : redirected to ZHIMS_C_IPD_POBILL_HD_SURGERY
}
