@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View ZHIMS_I_IPD_POSTBILL_DOC'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_POSTBILL_DOC
  as projection on ZHIMS_I_IPD_POSTBILL_DOC
{
  key patient_id,
  key adm_id,
  key vdate,
  key itemno,
      doc_visit_id,
      docreg,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_DOCTORS', element: 'DoctorName' },
      additionalBinding: [{ localElement: 'doc_visit_id' , element: 'DoctorId' , usage: #RESULT },
                    { localElement: 'docreg' , element: 'DoctorReg' , usage: #RESULT },
                    { localElement: 'doctype' , element: 'DoctorType' , usage: #RESULT }]}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      doc_name,
      doctype,
      sdate,
      vtime,
      cuky,
      @Semantics.amount.currencyCode: 'cuky'
      charge,
      appvd,
      nappvd,
      cancle,
      cancel_rsn,
      calremarks,
      display,
      zadd,
      zcreatedby,
      zcreatedat,
      zchngdby,
      zlcllastchanged,
      zlastchanged,
      /* Associations */
      _HDR : redirected to parent ZHIMS_C_IPD_POSTBILL_HD
}
