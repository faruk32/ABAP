@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS For IPD Doctor service'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZMIS_IPD_DOC_SERVICE
  as select from ZHIMS_I_IPD_DOC_VISIT_ITM as _doc
  //  association [1] to ZHIMS_I_PATIENT_REG as _pat       on $projection.patient_id = _pat.customerid
    inner join   ZHIMS_I_PATIENT_REG       as pat_reg on pat_reg.customerid = _doc.patient_id
    inner join   ZC_Userlocation           as uloc    on uloc.user_cb           = $session.user
                                                      and(
                                                        (
                                                          uloc.Location         = pat_reg.zloc_detl
                                                        )
                                                        or(
                                                          uloc.Location         = ''
                                                          and pat_reg.zloc_detl = 'KOLKATA'
                                                          or pat_reg.zloc_detl  = 'SILIGURI'
                                                        )
                                                      )
  association [1] to I_BusinessUserBasic as _createdby on $projection.zcreatedby = _createdby.UserID
  association [1] to I_BusinessUserBasic as _changedby on $projection.zchngdby = _changedby.UserID
{

  key _doc.patient_id,
  key _doc.adm_id                                                                              as admission_no,
  key _doc.vdate,
  key _doc.itemno,
      concat_with_space(pat_reg.zfname,concat_with_space(pat_reg.zmname,pat_reg.zlname, 1), 1) as patname,
      @Consumption.valueHelpDefinition: [
      { entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}
      ]
      pat_reg.zloc_detl                                                                        as Location,
      _doc.doc_visit_id                                                                        as Doctorid,
      //      concat(itemno,concat())
      _doc.docreg,
      _doc.doc_name                                                                            as docname,
      _doc.doctype,
      _doc.sdate                                                                               as docdate,
      _doc.vtime                                                                               as doctime,
      @Consumption.filter.defaultValue: 'INR'
      _doc.cuky,
      @Semantics.amount.currencyCode: 'cuky'
      _doc.charge                                                                              as amount,
      _doc.zcreatedby,
      _doc.zcreatedat,
      _doc.zchngdby,
      _doc.zlcllastchanged,
      _doc.zlastchanged,
      _changedby.PersonFullName                                                                as changedby,
      _createdby.PersonFullName                                                                as createdby,
      /* Associations */
      _doc._hdr,

      _createdby,
      _changedby
}
