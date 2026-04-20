@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Base View: Bed Master Details'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_ZBED_MASTER_DTLD
  as select from zbed_master_dtld
  //composition of target_data_source_name as _association_name
{
  key bedid           as Bedid,
  key bed_type        as BedType,
  key location        as Location,
      floor           as Floor,
      ward_no         as WardNo,
      ward_desc       as WardDesc,
      availability    as Availability,
      dummystatus     as Dummystatus,
      @Semantics.user.createdBy: true
      zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged

      //  key bedid           as Bedid,
      //      bed_type        as BedType,
      //      floor           as Floor,
      //      ward_no         as WardNo,
      //      ward_desc       as WardDesc,
      //      availability    as Availability,
      //      @Semantics.user.createdBy: true
      //      zcreatedby      as Zcreatedby,
      //      @Semantics.systemDateTime.createdAt: true
      //      zcreatedat      as Zcreatedat,
      //      @Semantics.user.lastChangedBy: true
      //      zchngdby        as Zchngdby,
      //      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      //      zlcllastchanged as Zlcllastchanged,
      //      @Semantics.systemDateTime.lastChangedAt: true
      //      zlastchanged    as Zlastchanged
      //      @Semantics.imageUrl: true
      //      'https://upload.wikimedia.org/wikipedia/commons/3/34/300-300_Logo.png?20231123110433' as img_url
      //    _association_name // Make association public
}
