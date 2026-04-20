@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Doctor Details of IPD ADM'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZDOC_I_IPD_DOC
  as select from ZVH_EXT_HOS_DOC  as _doc
    inner join   ZHIMS_I_DOC_SIGN as _docs on _docs.doctorid = ltrim( _doc.DoctorId, '0' )
{
  key _doc.DoctorId,
  key _doc.PurchasingOrganization,
     upper( _doc.DoctorName) as DoctorName,
      _doc.DoctorGroup,
      _doc.DoctorTypes
}
where
  _docs.doctoruserid = $session.user
