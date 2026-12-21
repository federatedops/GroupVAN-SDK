/// Catman API: low-level [CatmanClient] and public [GroupVANCatman].
library;

import '../core/exceptions.dart';
import '../core/response.dart';
import '../logging.dart';
import '../models/models.dart';
import 'base_client.dart';

/// Catman (catalog management) API client.
class CatmanClient extends ApiClient {
  const CatmanClient(super.httpClient, super.authManager);

  /// Get active ad campaigns for the authenticated member.
  Future<Result<List<Campaign>>> getCampaigns() async {
    try {
      final response = await get<List<dynamic>>(
        '/v3/catman/ads/campaigns',
        decoder: (data) => data as List<dynamic>,
      );

      final campaigns = response.data
          .map((item) => Campaign.fromJson(item as Map<String, dynamic>))
          .toList();

      return Success(campaigns);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to get campaigns: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to get campaigns: $e'),
      );
    }
  }

  /// Create a campaign, returning the created [Campaign].
  Future<Result<Campaign>> createCampaign(CampaignCreate campaign) async {
    try {
      final response = await post<Map<String, dynamic>>(
        '/v3/catman/ads/campaigns',
        data: campaign.toJson(),
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(Campaign.fromJson(response.data));
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to create campaign: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to create campaign: $e'),
      );
    }
  }

  /// Update a campaign, returning the updated [Campaign].
  Future<Result<Campaign>> updateCampaign(
    int campaignId,
    CampaignUpdate update,
  ) async {
    try {
      final response = await post<Map<String, dynamic>>(
        '/v3/catman/ads/campaigns/$campaignId',
        data: update.toJson(),
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(Campaign.fromJson(response.data));
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to update campaign: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to update campaign: $e'),
      );
    }
  }

  /// Soft-delete a campaign, returning the deleted campaign id.
  Future<Result<int>> deleteCampaign(int campaignId) async {
    try {
      final response = await delete<Map<String, dynamic>>(
        '/v3/catman/ads/campaigns/$campaignId',
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(response.data['campaign_id'] as int);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to delete campaign: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to delete campaign: $e'),
      );
    }
  }

  /// Create an ad under a campaign, returning the new ad id.
  Future<Result<int>> createAd(int campaignId, AdUpdate ad) async {
    try {
      final response = await post<Map<String, dynamic>>(
        '/v3/catman/ads/$campaignId/ads',
        data: ad.toJson(),
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(response.data['ad_id'] as int);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to create ad: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to create ad: $e'),
      );
    }
  }

  /// Update an ad, returning the ad id.
  Future<Result<int>> updateAd(int adId, AdUpdate ad) async {
    try {
      final response = await post<Map<String, dynamic>>(
        '/v3/catman/ads/ads/$adId',
        data: ad.toJson(),
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(response.data['ad_id'] as int);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to update ad: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to update ad: $e'),
      );
    }
  }

  /// Soft-delete an ad, returning the deleted ad id.
  Future<Result<int>> deleteAd(int adId) async {
    try {
      final response = await delete<Map<String, dynamic>>(
        '/v3/catman/ads/ads/$adId',
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(response.data['ad_id'] as int);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to delete ad: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to delete ad: $e'),
      );
    }
  }

  /// List the authenticated member's custom catalogs.
  Future<Result<List<CustomCatalog>>> getCatalogs() async {
    try {
      final response = await get<Map<String, dynamic>>(
        '/v3/catman/custom_catalogs/',
        decoder: (data) => data as Map<String, dynamic>,
      );

      final catalogs = (response.data['catalogs'] as List<dynamic>? ?? const [])
          .map((c) => CustomCatalog.fromJson(c as Map<String, dynamic>))
          .toList();

      return Success(catalogs);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to get catalogs: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to get catalogs: $e'),
      );
    }
  }

  /// List the authenticated user's custom categories, ordered by name.
  Future<Result<List<CustomCategory>>> getCustomCategories() async {
    try {
      final response = await get<Map<String, dynamic>>(
        '/v3/catman/categories/custom/',
        decoder: (data) => data as Map<String, dynamic>,
      );

      final categories =
          (response.data['categories'] as List<dynamic>? ?? const [])
              .map((c) => CustomCategory.fromJson(c as Map<String, dynamic>))
              .toList();

      return Success(categories);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to get custom categories: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to get custom categories: $e'),
      );
    }
  }

  /// List the part types with application data assigned to the user's custom
  /// category [categoryId]. Fails with 404 if the category is not the user's.
  Future<Result<List<CustomCategoryPartType>>> getCustomCategoryPartTypes(
    int categoryId,
  ) async {
    try {
      final response = await get<Map<String, dynamic>>(
        '/v3/catman/categories/custom/$categoryId/part_types',
        decoder: (data) => data as Map<String, dynamic>,
      );

      final partTypes =
          (response.data['part_types'] as List<dynamic>? ?? const [])
              .map(
                (p) =>
                    CustomCategoryPartType.fromJson(p as Map<String, dynamic>),
              )
              .toList();

      return Success(partTypes);
    } catch (e) {
      GroupVanLogger.catman.severe(
        'Failed to get custom category part types: $e',
      );
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to get custom category part types: $e'),
      );
    }
  }

  /// GET a catman list endpoint and decode the list under [key].
  Future<Result<List<T>>> _getList<T>(
    String path,
    String key,
    T Function(Map<String, dynamic>) fromJson,
    String description,
  ) async {
    try {
      final response = await get<Map<String, dynamic>>(
        path,
        decoder: (data) => data as Map<String, dynamic>,
      );

      final items = (response.data[key] as List<dynamic>? ?? const [])
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList();

      return Success(items);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to get $description: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to get $description: $e'),
      );
    }
  }

  /// List the Total Job categories, ordered by name.
  Future<Result<List<SharedCategory>>> getTotalJobCategories() => _getList(
    '/v3/catman/categories/total_job/',
    'categories',
    SharedCategory.fromJson,
    'total job categories',
  );

  /// List the part types with application data in the Total Job category
  /// [categoryId]. Fails with 404 if the category does not exist.
  Future<Result<List<SharedCategoryPartType>>> getTotalJobPartTypes(
    int categoryId,
  ) => _getList(
    '/v3/catman/categories/total_job/$categoryId/part_types',
    'part_types',
    SharedCategoryPartType.fromJson,
    'total job part types',
  );

  /// List the part shadow groups, ordered by name.
  Future<Result<List<SharedCategory>>> getPartShadowGroups() => _getList(
    '/v3/catman/categories/part_shadowing/',
    'categories',
    SharedCategory.fromJson,
    'part shadow groups',
  );

  /// List the part types with application data in the part shadow group
  /// [categoryId]. Fails with 404 if the group does not exist.
  Future<Result<List<SharedCategoryPartType>>> getPartShadowGroupPartTypes(
    int categoryId,
  ) => _getList(
    '/v3/catman/categories/part_shadowing/$categoryId/part_types',
    'part_types',
    SharedCategoryPartType.fromJson,
    'part shadow group part types',
  );

  /// List every part shadow group containing [partTypeId], each with its
  /// part types. Empty if the part type is in no group.
  Future<Result<List<ShadowGroup>>> getPartTypeShadowGroups(int partTypeId) =>
      _getList(
        '/v3/catman/categories/part_shadowing/part_types/$partTypeId/groups',
        'groups',
        ShadowGroup.fromJson,
        'part type shadow groups',
      );

  /// List every part type that has slang terms, ordered by name.
  Future<Result<List<SlangPartType>>> getSlangDefinitions() => _getList(
    '/v3/catman/categories/slang/',
    'part_types',
    SlangPartType.fromJson,
    'slang definitions',
  );

  /// Create a custom catalog, returning the new catalog id.
  Future<Result<int>> createCatalog(CatalogCreateRequest catalog) async {
    try {
      final response = await post<Map<String, dynamic>>(
        '/v3/catman/custom_catalogs/create',
        data: catalog.toJson(),
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(response.data['catalog_id'] as int);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to create catalog: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to create catalog: $e'),
      );
    }
  }

  /// Update a custom catalog, returning the catalog id. Omitted fields on
  /// [update] are left unchanged (PATCH).
  Future<Result<int>> updateCatalog(
    int catalogId,
    CatalogUpdateRequest update,
  ) async {
    try {
      final response = await patch<Map<String, dynamic>>(
        '/v3/catman/custom_catalogs/$catalogId',
        data: update.toJson(),
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(response.data['catalog_id'] as int);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to update catalog: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to update catalog: $e'),
      );
    }
  }

  /// Soft-delete a custom catalog, returning the deleted catalog id.
  Future<Result<int>> deleteCatalog(int catalogId) async {
    try {
      final response = await delete<Map<String, dynamic>>(
        '/v3/catman/custom_catalogs/$catalogId',
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(response.data['catalog_id'] as int);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to delete catalog: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to delete catalog: $e'),
      );
    }
  }

  /// Import commodity rows into a catalog, returning the [CatalogImportResult].
  Future<Result<CatalogImportResult>> importCatalog(
    CatalogImportRequest request,
  ) async {
    try {
      final response = await post<Map<String, dynamic>>(
        '/v3/catman/custom_catalogs/import',
        data: request.toJson(),
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(CatalogImportResult.fromJson(response.data));
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to import catalog: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to import catalog: $e'),
      );
    }
  }

  /// Get a catalog's contents (categories -> part types -> parts).
  ///
  /// [partTypeId] 0 (the default) returns the whole catalog; a specific id
  /// filters to that part type.
  Future<Result<CatalogData>> getCatalogData(
    int catalogId, {
    int partTypeId = 0,
  }) async {
    try {
      final response = await get<Map<String, dynamic>>(
        '/v3/catman/custom_catalogs/$catalogId/data',
        queryParameters: {'part_type_id': partTypeId},
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(CatalogData.fromJson(response.data));
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to get catalog data: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to get catalog data: $e'),
      );
    }
  }

  /// Search the authenticated member's accounts matching [query] (username
  /// substring). Optionally filter by [userType] and cap results with [limit]
  /// (1-1500, default 100). Callers with the `catalog_developer` role may
  /// pass [memberNumber] to search another member's accounts; anyone else
  /// supplying it receives an authorization error.
  Future<Result<List<UserAccount>>> searchAccounts(
    String query, {
    UserType? userType,
    String? memberNumber,
    int limit = 100,
  }) async {
    try {
      final response = await get<List<dynamic>>(
        '/v3/catman/users/search',
        queryParameters: {
          'query': query,
          if (userType != null) 'user_type': userType.value,
          if (memberNumber != null) 'member_number': memberNumber,
          'limit': limit,
        },
        decoder: (data) => data as List<dynamic>,
      );

      final accounts = response.data
          .map((item) => UserAccount.fromJson(item as Map<String, dynamic>))
          .toList();

      return Success(accounts);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to search accounts: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to search accounts: $e'),
      );
    }
  }

  /// Create [user] within the authenticated member. The new user is emailed
  /// a generated password. Fails with 400 when the username or email is taken.
  Future<Result<CreatedUser>> createUser(NewUser user) async {
    try {
      final response = await post<Map<String, dynamic>>(
        '/v3/catman/users/create',
        data: user.toJson(),
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(CreatedUser.fromJson(response.data));
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to create user: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to create user: $e'),
      );
    }
  }

  /// Get full detail for the user [userId] within the authenticated member.
  Future<Result<UserDetail>> getUserDetail(int userId) async {
    try {
      final response = await get<Map<String, dynamic>>(
        '/v3/catman/users/detail/$userId',
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(UserDetail.fromJson(response.data));
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to get user detail: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to get user detail: $e'),
      );
    }
  }

  /// Edit the user [userId] within the authenticated member, returning the
  /// updated detail. Fails with 400 on invalid fields, an invalid address or
  /// catalog region, or an email already in use.
  Future<Result<UserDetail>> updateUser(int userId, UserUpdate update) async {
    try {
      final response = await patch<Map<String, dynamic>>(
        '/v3/catman/users/$userId',
        data: update.toJson(),
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(UserDetail.fromJson(response.data));
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to update user: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to update user: $e'),
      );
    }
  }

  /// Get the locations assigned to the user [userId] within the authenticated
  /// member.
  Future<Result<List<Location>>> getUserLocations(String userId) async {
    try {
      final response = await get<Map<String, dynamic>>(
        '/v3/catman/users/locations/',
        queryParameters: {'user_id': userId},
        decoder: (data) => data as Map<String, dynamic>,
      );

      final locations =
          (response.data['locations'] as List<dynamic>? ?? const [])
              .map((l) => Location.fromJson(l as Map<String, dynamic>))
              .toList();

      return Success(locations);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to get user locations: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to get user locations: $e'),
      );
    }
  }

  /// Add a location assignment to the user [userId], returning the user's
  /// updated location list.
  Future<Result<List<Location>>> addUserLocation(
    String userId,
    UserLocationInput location,
  ) async {
    try {
      final response = await post<Map<String, dynamic>>(
        '/v3/catman/users/locations/',
        data: {'user_id': userId, 'location': location.toJson()},
        decoder: (data) => data as Map<String, dynamic>,
      );

      final locations =
          (response.data['locations'] as List<dynamic>? ?? const [])
              .map((l) => Location.fromJson(l as Map<String, dynamic>))
              .toList();

      return Success(locations);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to add user location: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to add user location: $e'),
      );
    }
  }

  /// Remove the location [locationId] from the user [userId], returning the
  /// user's updated location list. The primary location cannot be deleted.
  Future<Result<List<Location>>> deleteUserLocation(
    String userId,
    String locationId,
  ) async {
    try {
      final response = await delete<Map<String, dynamic>>(
        '/v3/catman/users/locations/',
        data: {'user_id': userId, 'location_id': locationId},
        decoder: (data) => data as Map<String, dynamic>,
      );

      final locations =
          (response.data['locations'] as List<dynamic>? ?? const [])
              .map((l) => Location.fromJson(l as Map<String, dynamic>))
              .toList();

      return Success(locations);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to delete user location: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to delete user location: $e'),
      );
    }
  }

  /// Reorder the locations of the user [userId], returning the user's updated
  /// location list. [locationIds] must list every assigned location exactly
  /// once; the first becomes the primary location and must have can_order set.
  Future<Result<List<Location>>> reorderUserLocations(
    String userId,
    List<String> locationIds,
  ) async {
    try {
      final response = await put<Map<String, dynamic>>(
        '/v3/catman/users/locations/order',
        data: {'user_id': userId, 'location_ids': locationIds},
        decoder: (data) => data as Map<String, dynamic>,
      );

      final locations =
          (response.data['locations'] as List<dynamic>? ?? const [])
              .map((l) => Location.fromJson(l as Map<String, dynamic>))
              .toList();

      return Success(locations);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to reorder user locations: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to reorder user locations: $e'),
      );
    }
  }

  /// List all user types that can be assigned to users.
  Future<Result<List<UserTypeInfo>>> getUserTypes() async {
    try {
      final response = await get<List<dynamic>>(
        '/v3/catman/users/types',
        decoder: (data) => data as List<dynamic>,
      );

      final types = response.data
          .map((t) => UserTypeInfo.fromJson(t as Map<String, dynamic>))
          .toList();

      return Success(types);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to get user types: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to get user types: $e'),
      );
    }
  }

  /// List all roles that can be granted to users.
  Future<Result<List<UserRole>>> getRoles() async {
    try {
      final response = await get<List<dynamic>>(
        '/v3/catman/users/roles/',
        decoder: (data) => data as List<dynamic>,
      );

      final roles = response.data
          .map((r) => UserRole.fromJson(r as Map<String, dynamic>))
          .toList();

      return Success(roles);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to get roles: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to get roles: $e'),
      );
    }
  }

  /// Get the roles granted to the user [userId] within the authenticated
  /// member.
  Future<Result<List<UserRole>>> getUserRoles(int userId) async {
    try {
      final response = await get<Map<String, dynamic>>(
        '/v3/catman/users/roles/user/$userId',
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(_rolesFromJson(response.data));
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to get user roles: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to get user roles: $e'),
      );
    }
  }

  /// List every user holding the role [roleId] across all members, capped at
  /// [limit] (1-1500, default 100). Requires the developer role.
  Future<Result<List<RoleUser>>> getRoleUsers(
    int roleId, {
    int limit = 100,
  }) async {
    try {
      final response = await get<Map<String, dynamic>>(
        '/v3/catman/users/roles/$roleId/users',
        queryParameters: {'limit': limit},
        decoder: (data) => data as Map<String, dynamic>,
      );

      final users = (response.data['users'] as List<dynamic>? ?? const [])
          .map((u) => RoleUser.fromJson(u as Map<String, dynamic>))
          .toList();

      return Success(users);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to get role users: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to get role users: $e'),
      );
    }
  }

  /// Grant the role [roleId] to the user [userId], returning the user's
  /// updated role list. Requires the developer role.
  Future<Result<List<UserRole>>> grantUserRole(int userId, int roleId) async {
    try {
      final response = await post<Map<String, dynamic>>(
        '/v3/catman/users/roles/',
        data: {'user_id': userId, 'role_id': roleId},
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(_rolesFromJson(response.data));
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to grant user role: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to grant user role: $e'),
      );
    }
  }

  /// Revoke the role [roleId] from the user [userId], returning the user's
  /// updated role list. Requires the developer role.
  Future<Result<List<UserRole>>> revokeUserRole(int userId, int roleId) async {
    try {
      final response = await delete<Map<String, dynamic>>(
        '/v3/catman/users/roles/',
        data: {'user_id': userId, 'role_id': roleId},
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(_rolesFromJson(response.data));
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to revoke user role: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to revoke user role: $e'),
      );
    }
  }

  List<UserRole> _rolesFromJson(Map<String, dynamic> json) =>
      (json['roles'] as List<dynamic>? ?? const [])
          .map((r) => UserRole.fromJson(r as Map<String, dynamic>))
          .toList();

  /// List the authenticated member's locations, optionally capped at [limit]
  /// (1-1000). All locations are returned when [limit] is omitted.
  ///
  /// When [query] is given, only locations whose id or company name contains it
  /// are returned. A blank [query] is treated as no filter.
  Future<Result<List<MemberLocation>>> getMemberLocations({
    int? limit,
    String? query,
  }) async {
    try {
      final response = await get<List<dynamic>>(
        '/v3/catman/locations/',
        queryParameters: {
          if (limit != null) 'limit': limit,
          if (query != null && query.trim().isNotEmpty) 'query': query.trim(),
        },
        decoder: (data) => data as List<dynamic>,
      );

      final locations = response.data
          .map((l) => MemberLocation.fromJson(l as Map<String, dynamic>))
          .toList();

      return Success(locations);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to get member locations: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to get member locations: $e'),
      );
    }
  }

  /// Create [location] within the authenticated member, returning the new
  /// location's full detail. Fails with 409 when the id is already in use.
  Future<Result<LocationDetails>> createMemberLocation(
    NewLocation location,
  ) async {
    try {
      final response = await post<Map<String, dynamic>>(
        '/v3/catman/locations/',
        data: location.toJson(),
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(LocationDetails.fromJson(response.data));
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to create member location: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to create member location: $e'),
      );
    }
  }

  /// Get full detail for the location [locationId] within the authenticated
  /// member.
  Future<Result<LocationDetails>> getMemberLocation(String locationId) async {
    try {
      final response = await get<Map<String, dynamic>>(
        '/v3/catman/locations/$locationId',
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(LocationDetails.fromJson(response.data));
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to get member location: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to get member location: $e'),
      );
    }
  }

  /// Apply [update] to the location [locationId] within the authenticated
  /// member, returning the updated location. Fields omitted from [update] are
  /// left unchanged (PATCH).
  Future<Result<LocationDetails>> updateMemberLocation(
    String locationId,
    LocationUpdate update,
  ) async {
    try {
      final response = await patch<Map<String, dynamic>>(
        '/v3/catman/locations/$locationId',
        data: update.toJson(),
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(LocationDetails.fromJson(response.data));
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to update member location: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to update member location: $e'),
      );
    }
  }

  /// List the catalog regions belonging to the member [memberNumber].
  Future<Result<List<CatalogRegion>>> getMemberCatalogRegions(
    String memberNumber,
  ) async {
    try {
      final response = await get<List<dynamic>>(
        '/v3/catman/members/$memberNumber/catalog-regions',
        decoder: (data) => data as List<dynamic>,
      );

      final regions = response.data
          .map((r) => CatalogRegion.fromJson(r as Map<String, dynamic>))
          .toList();

      return Success(regions);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to get member catalog regions: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to get member catalog regions: $e'),
      );
    }
  }

  /// Get the public URL of the default logo for the member [memberNumber].
  Future<Result<String>> getMemberLogo(String memberNumber) async {
    try {
      final response = await get<Map<String, dynamic>>(
        '/v3/catman/members/$memberNumber/logo',
        decoder: (data) => data as Map<String, dynamic>,
      );

      return Success(response.data['url'] as String);
    } catch (e) {
      GroupVanLogger.catman.severe('Failed to get member logo: $e');
      return Failure(
        e is GroupVanException
            ? e
            : NetworkException('Failed to get member logo: $e'),
      );
    }
  }
}

/// Namespaced catman API
class GroupVANCatman {
  final CatmanClient _client;

  const GroupVANCatman(this._client);

  /// Get active ad campaigns for the authenticated member.
  Future<List<Campaign>> getCampaigns() async {
    final result = await _client.getCampaigns();
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Create a campaign, returning the created [Campaign].
  Future<Campaign> createCampaign(CampaignCreate campaign) async {
    final result = await _client.createCampaign(campaign);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Update a campaign, returning the updated [Campaign].
  Future<Campaign> updateCampaign(int campaignId, CampaignUpdate update) async {
    final result = await _client.updateCampaign(campaignId, update);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Soft-delete a campaign, returning the deleted campaign id.
  Future<int> deleteCampaign(int campaignId) async {
    final result = await _client.deleteCampaign(campaignId);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Create an ad under a campaign, returning the new ad id.
  Future<int> createAd(int campaignId, AdUpdate ad) async {
    final result = await _client.createAd(campaignId, ad);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Update an ad, returning the ad id.
  Future<int> updateAd(int adId, AdUpdate ad) async {
    final result = await _client.updateAd(adId, ad);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Soft-delete an ad, returning the deleted ad id.
  Future<int> deleteAd(int adId) async {
    final result = await _client.deleteAd(adId);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// List the authenticated member's custom catalogs.
  Future<List<CustomCatalog>> getCatalogs() async {
    final result = await _client.getCatalogs();
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// List the authenticated user's custom categories, ordered by name.
  Future<List<CustomCategory>> getCustomCategories() async {
    final result = await _client.getCustomCategories();
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// List the part types with application data assigned to the user's custom
  /// category [categoryId].
  Future<List<CustomCategoryPartType>> getCustomCategoryPartTypes(
    int categoryId,
  ) async {
    final result = await _client.getCustomCategoryPartTypes(categoryId);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// List the Total Job categories, ordered by name.
  Future<List<SharedCategory>> getTotalJobCategories() async {
    final result = await _client.getTotalJobCategories();
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// List the part types with application data in the Total Job category
  /// [categoryId].
  Future<List<SharedCategoryPartType>> getTotalJobPartTypes(
    int categoryId,
  ) async {
    final result = await _client.getTotalJobPartTypes(categoryId);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// List the part shadow groups, ordered by name.
  Future<List<SharedCategory>> getPartShadowGroups() async {
    final result = await _client.getPartShadowGroups();
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// List the part types with application data in the part shadow group
  /// [categoryId].
  Future<List<SharedCategoryPartType>> getPartShadowGroupPartTypes(
    int categoryId,
  ) async {
    final result = await _client.getPartShadowGroupPartTypes(categoryId);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// List every part shadow group containing [partTypeId], each with its
  /// part types.
  Future<List<ShadowGroup>> getPartTypeShadowGroups(int partTypeId) async {
    final result = await _client.getPartTypeShadowGroups(partTypeId);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// List every part type that has slang terms, ordered by name.
  Future<List<SlangPartType>> getSlangDefinitions() async {
    final result = await _client.getSlangDefinitions();
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Create a custom catalog, returning the new catalog id.
  Future<int> createCatalog(CatalogCreateRequest catalog) async {
    final result = await _client.createCatalog(catalog);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Update a custom catalog, returning the catalog id. Omitted fields on
  /// [update] are left unchanged (PATCH).
  Future<int> updateCatalog(int catalogId, CatalogUpdateRequest update) async {
    final result = await _client.updateCatalog(catalogId, update);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Soft-delete a custom catalog, returning the deleted catalog id.
  Future<int> deleteCatalog(int catalogId) async {
    final result = await _client.deleteCatalog(catalogId);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Import commodity rows into a catalog, returning the [CatalogImportResult].
  Future<CatalogImportResult> importCatalog(
    CatalogImportRequest request,
  ) async {
    final result = await _client.importCatalog(request);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Get a catalog's contents (categories -> part types -> parts).
  ///
  /// [partTypeId] 0 (the default) returns the whole catalog; a specific id
  /// filters to that part type.
  Future<CatalogData> getCatalogData(
    int catalogId, {
    int partTypeId = 0,
  }) async {
    final result = await _client.getCatalogData(
      catalogId,
      partTypeId: partTypeId,
    );
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Search the authenticated member's accounts matching [query] (username
  /// substring). Optionally filter by [userType] and cap results with [limit]
  /// (1-1500, default 100). Callers with the `catalog_developer` role may
  /// pass [memberNumber] to search another member's accounts; anyone else
  /// supplying it receives an authorization error.
  Future<List<UserAccount>> searchAccounts(
    String query, {
    UserType? userType,
    String? memberNumber,
    int limit = 100,
  }) async {
    final result = await _client.searchAccounts(
      query,
      userType: userType,
      memberNumber: memberNumber,
      limit: limit,
    );
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Create [user] within the authenticated member. The new user is emailed
  /// a generated password.
  Future<CreatedUser> createUser(NewUser user) async {
    final result = await _client.createUser(user);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Get full detail for the user [userId] within the authenticated member.
  Future<UserDetail> getUserDetail(int userId) async {
    final result = await _client.getUserDetail(userId);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Edit the user [userId] within the authenticated member, returning the
  /// updated detail.
  Future<UserDetail> updateUser(int userId, UserUpdate update) async {
    final result = await _client.updateUser(userId, update);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Get the locations assigned to the user [userId] within the authenticated
  /// member.
  Future<List<Location>> getUserLocations(String userId) async {
    final result = await _client.getUserLocations(userId);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Add a location assignment to the user [userId], returning the user's
  /// updated location list.
  Future<List<Location>> addUserLocation(
    String userId,
    UserLocationInput location,
  ) async {
    final result = await _client.addUserLocation(userId, location);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Remove the location [locationId] from the user [userId], returning the
  /// user's updated location list. The primary location cannot be deleted.
  Future<List<Location>> deleteUserLocation(
    String userId,
    String locationId,
  ) async {
    final result = await _client.deleteUserLocation(userId, locationId);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Reorder the locations of the user [userId], returning the user's updated
  /// location list. [locationIds] must list every assigned location exactly
  /// once; the first becomes the primary location and must have can_order set.
  Future<List<Location>> reorderUserLocations(
    String userId,
    List<String> locationIds,
  ) async {
    final result = await _client.reorderUserLocations(userId, locationIds);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// List all user types that can be assigned to users.
  Future<List<UserTypeInfo>> getUserTypes() async {
    final result = await _client.getUserTypes();
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// List all roles that can be granted to users.
  Future<List<UserRole>> getRoles() async {
    final result = await _client.getRoles();
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Get the roles granted to the user [userId] within the authenticated
  /// member.
  Future<List<UserRole>> getUserRoles(int userId) async {
    final result = await _client.getUserRoles(userId);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// List every user holding the role [roleId] across all members, capped at
  /// [limit] (1-1500, default 100). Requires the developer role.
  Future<List<RoleUser>> getRoleUsers(int roleId, {int limit = 100}) async {
    final result = await _client.getRoleUsers(roleId, limit: limit);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Grant the role [roleId] to the user [userId], returning the user's
  /// updated role list. Requires the developer role.
  Future<List<UserRole>> grantUserRole(int userId, int roleId) async {
    final result = await _client.grantUserRole(userId, roleId);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Revoke the role [roleId] from the user [userId], returning the user's
  /// updated role list. Requires the developer role.
  Future<List<UserRole>> revokeUserRole(int userId, int roleId) async {
    final result = await _client.revokeUserRole(userId, roleId);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// List the authenticated member's locations, optionally capped at [limit]
  /// (1-1000). All locations are returned when [limit] is omitted.
  ///
  /// When [query] is given, only locations whose id or company name contains it
  /// are returned. A blank [query] is treated as no filter.
  Future<List<MemberLocation>> getMemberLocations({
    int? limit,
    String? query,
  }) async {
    final result = await _client.getMemberLocations(limit: limit, query: query);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Create [location] within the authenticated member, returning the new
  /// location's full detail.
  Future<LocationDetails> createMemberLocation(NewLocation location) async {
    final result = await _client.createMemberLocation(location);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Get full detail for the location [locationId] within the authenticated
  /// member.
  Future<LocationDetails> getMemberLocation(String locationId) async {
    final result = await _client.getMemberLocation(locationId);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Apply [update] to the location [locationId] within the authenticated
  /// member, returning the updated location.
  Future<LocationDetails> updateMemberLocation(
    String locationId,
    LocationUpdate update,
  ) async {
    final result = await _client.updateMemberLocation(locationId, update);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// List the catalog regions belonging to the member [memberNumber].
  Future<List<CatalogRegion>> getMemberCatalogRegions(
    String memberNumber,
  ) async {
    final result = await _client.getMemberCatalogRegions(memberNumber);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }

  /// Get the public URL of the default logo for the member [memberNumber].
  Future<String> getMemberLogo(String memberNumber) async {
    final result = await _client.getMemberLogo(memberNumber);
    if (result.isFailure) {
      throw Exception('Unexpected error: ${result.error}');
    }
    return result.value;
  }
}
