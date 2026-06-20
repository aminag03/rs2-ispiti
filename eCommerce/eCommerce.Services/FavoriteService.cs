using Azure;
using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services.Database;
using eCommerce.Services.Validators;
using FluentValidation;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services
{
    public class FavoriteService
    : BaseCRUDService<FavoriteIB220188, FavoriteResponse, FavoriteSearchObject, FavoriteUpsertRequest, FavoriteUpsertRequest>,
        IFavoriteService
    {
        private const string AdminRole = "Admin";

        private readonly IAuthenticatedUserAccessor _userAccessor;

        public FavoriteService(
            ECommerceDbContext dbContext,
            IMapper mapper,
            IValidator<FavoriteUpsertRequest> upsertValidator,
            IAuthenticatedUserAccessor userAccessor)
            : base(dbContext, mapper, upsertValidator, upsertValidator)
        {
            _userAccessor = userAccessor;
        }

        protected override async Task<IQueryable<FavoriteIB220188>> IncludeRelatedEntitiesAsync(FavoriteSearchObject? search, IQueryable<FavoriteIB220188> query = null)
        {
            return query.Include(f => f.User).Include(f => f.Product);
        }

        protected override IEnumerable<FavoriteIB220188> ApplyFilters(IEnumerable<FavoriteIB220188> query, FavoriteSearchObject? search)
        {
            if (_userAccessor.IsInRole(AdminRole))
            {
                if (search?.UserId.HasValue == true)
                {
                    query = query.Where(r => r.UserId == search.UserId.Value);
                }
            }
            else
            {
                var userId = _userAccessor.GetUserId();
                if (userId.HasValue)
                {
                    query = query.Where(r => r.UserId == userId.Value);
                }
            }

            if (search?.ProductId.HasValue == true)
            {
                query = query.Where(r => r.ProductId == search.ProductId.Value);
            }

            if (search?.DateTimeFrom.HasValue == true)
            {
                query = query.Where(r => r.CreatedAt >= search.DateTimeFrom);
            }

            if (search?.DateTimeTo.HasValue == true)
            {
                query = query.Where(r => r.CreatedAt <= search.DateTimeTo);
            }

            return query;
        }

        public override async Task<PageResult<FavoriteResponse>> GetAllAsync(FavoriteSearchObject? search = null)
        {
            IEnumerable<FavoriteIB220188> query = this._dbContext.Set<FavoriteIB220188>();

            query = await IncludeRelatedEntitiesAsync(search, query.AsQueryable());
            query = ApplyFilters(query, search);

            int? totalCount = null;

            if (search.IncludeTotalCount ?? false)
            {
                totalCount = query.Count();
            }

            if (!string.IsNullOrWhiteSpace(search.SortBy))
            {
                //TODO: parametrize sortBy to prevent SQL injection
                //query = query.AsQueryable().OrderBy(search.SortBy);
            }

            if (search.Page.HasValue)
            {
                query = query.Skip((search.Page.Value - 1) * search.PageSize.Value);
            }

            if (search.PageSize.HasValue)
            {
                query = query.Take(search.PageSize.Value);
            }

            var list = query.Select(item => new FavoriteResponse
            {
                Id = item.Id,
                UserId = item.UserId,
                UserName = item.User.FirstName + " " + item.User.LastName,
                ProductId = item.ProductId,
                ProductName = item.Product.Name,
                CreatedAt = item.CreatedAt
            }).ToList();

            var pageResult = new PageResult<FavoriteResponse>
            {
                Items = list,
                TotalCount = totalCount
            };

            return await Task.FromResult(pageResult);
        }

        public override async Task<FavoriteResponse> GetByIdAsync(int id)
        {
            var entity = await _dbContext.Favorites.Include(f => f.User).Include(f => f.Product).FirstOrDefaultAsync(f => f.Id == id);
            if (entity == null)
            {
                throw new KeyNotFoundException($"{typeof(FavoriteIB220188).Name} with id {id} not found.");
            }

            return new FavoriteResponse
            {
                Id = entity.Id,
                UserId = entity.UserId,
                UserName = entity.User.FirstName + " " + entity.User.LastName,
                ProductId = entity.ProductId,
                ProductName = entity.Product.Name,
                CreatedAt = entity.CreatedAt
            };
        }

        public async Task<FavoriteResponse> GetFirstUserProductFavorite(int userId, int productId)
        {
            var entity = await _dbContext.Favorites.Include(f => f.User).Include(f => f.Product).
                Where(f => f.UserId == userId && f.ProductId == productId).FirstOrDefaultAsync();
            if (entity == null) {
                return null;
            }

            return new FavoriteResponse
            {
                Id = entity.Id,
                UserId = entity.UserId,
                UserName = entity.User.FirstName + " " + entity.User.LastName,
                ProductId = entity.ProductId,
                ProductName = entity.Product.Name,
                CreatedAt = entity.CreatedAt
            };
        }
    }
}
