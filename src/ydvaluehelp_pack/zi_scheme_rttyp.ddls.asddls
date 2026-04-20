@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZSCHEME_RTTYP_TY'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_SCHEME_RTTYP as select from zscheme_rttyp_ty

{
    key sid as Sid,
    key scheme as Scheme
//    schemerttyp as Schemerttyp
  
}
