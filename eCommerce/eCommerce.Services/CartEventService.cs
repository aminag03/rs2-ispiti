using Azure;
using eCommerce.Model.Exceptions;
using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services.Database;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services
{
    public class CartEventService : BaseReadService<CartEventIB220188, CartEventResponse, CartEventSearchObject>, ICartEventService
    {
        private readonly IAuthenticatedUserAccessor _userAccessor;

        public CartEventService(ECommerceDbContext dbContext, IMapper mapper, IAuthenticatedUserAccessor userAccessor)
            : base(mapper, dbContext)
        {
            _userAccessor = userAccessor;
        }

        protected override async Task<IQueryable<CartEventIB220188>> IncludeRelatedEntitiesAsync(
            CartEventSearchObject? search,
            IQueryable<CartEventIB220188> query = null!)
        {
            return await Task.FromResult(query.Include(o => o.Cart).Include(o => o.User)
                .Include(o => o.CartItem).ThenInclude(o => o.Product));
        }

        protected override IEnumerable<CartEventIB220188> ApplyFilters(IEnumerable<CartEventIB220188> query, CartEventSearchObject? search)
        {
            if (search?.UserId.HasValue == true)
            {
                query = query.Where(o => o.UserId == search.UserId.Value);
            }

            if (search?.EventType.HasValue == true)
            {
                query = query.Where(o => o.EventType == search.EventType);
            }

            return query;
        }

        public virtual async Task<PageResult<CartEventResponse>> GetAllAsync(CartEventSearchObject? search = null)
        {
            IEnumerable<CartEventIB220188> query = this._dbContext.Set<CartEventIB220188>();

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

            var list = query.Select(entity => new CartEventResponse
            {
                Id = entity.Id,
                CreatedAt = entity.CreatedAt,
                UserId = entity.UserId,
                UserName = entity.User.FirstName + " " + entity.User.LastName,
                CartId = entity.CartId,
                CartItemId = entity.CartItemId,
                EventType = entity.EventType,
                ProductName = entity.ProductName, //entity.CartItemId == null ? null : entity.CartItem?.Product.Name,
                Price = entity.Price, //entity.CartItemId == null ? null : entity.CartItem?.Product.Price,
                OldQuantity = entity.OldQuantity,
                NewQuantity = entity.NewQuantity
            }).ToList();

            var pageResult = new PageResult<CartEventResponse>
            {
                Items = list,
                TotalCount = totalCount
            };

            return await Task.FromResult(pageResult);
        }

        public virtual async Task<CartEventResponse> GetByIdAsync(int id)
        {
            var entity = await _dbContext.CartEvents.Include(c => c.User).Include(c => c.Cart)
                .Include(c => c.CartItem).ThenInclude(ci => ci.Product)
                .Where(c => c.Id == id).FirstOrDefaultAsync();
            if (entity == null)
            {
                throw new KeyNotFoundException($"{typeof(CartEventIB220188).Name} with id {id} not found.");
            }

            return new CartEventResponse
            {
                Id = entity.Id,
                CreatedAt = entity.CreatedAt,
                UserId = entity.UserId,
                UserName = entity.User.FirstName + " " + entity.User.LastName,
                CartId = entity.CartId,
                CartItemId = entity.CartItemId,
                EventType = entity.EventType,
                ProductName = entity.ProductName, //entity.CartItemId == null ? null : entity.CartItem?.Product.Name,
                Price = entity.Price, //entity.CartItemId == null ? null : entity.CartItem?.Product.Price,
                OldQuantity = entity.OldQuantity,
                NewQuantity = entity.NewQuantity
            };
        }
    }
}
