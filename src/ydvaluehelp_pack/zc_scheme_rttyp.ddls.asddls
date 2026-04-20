@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZSCHEME_RTTYP_TY'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.resultSet.sizeCategory: #XS

define root view entity ZC_SCHEME_RTTYP
  provider contract transactional_query as projection on ZI_SCHEME_RTTYP
{
    key Sid,
    key Scheme
//    Schemerttyp
}
