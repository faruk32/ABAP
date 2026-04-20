@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'TMG: IPD SPR | Service Type Tagging'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZI_SERVICE_CONFIG
  as select from zservice_config
{
  key material          as Material,
      mat_desc          as MaterialDescription,
      matgrp            as MaterialGroup,
      service_type      as ServiceType,
      service_type_desc as ServiceTypeDescription,

      // Audit Fields with Semantics
      @Semantics.user.createdBy: true
      zcreatedby        as CreatedBy,

      @Semantics.systemDateTime.createdAt: true
      zcreatedat        as CreatedAt,

      @Semantics.user.lastChangedBy: true
      zchngdby          as LastChangedBy,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged   as LocalLastChangedAt,

      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged      as LastChangedAt
}
