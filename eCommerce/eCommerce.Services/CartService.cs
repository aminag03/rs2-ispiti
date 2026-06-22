using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services.Database;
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
    public class CartService : BaseCRUDService<Cart, CartResponse, CartSearchObject, CartUpsertRequest, CartUpsertRequest>, ICartService
    {
        public CartService(ECommerceDbContext dbContext, IMapper mapper, IValidator<CartUpsertRequest> upsertValidator)
            : base(dbContext, mapper, upsertValidator, upsertValidator)
        {
        }

        protected override async Task<IQueryable<Cart>> IncludeRelatedEntitiesAsync(
        CartSearchObject? search,
        IQueryable<Cart> query = null!)
        {
            return await Task.FromResult(query.Include(o => o.CartItems).ThenInclude(oi => oi.Product));
        }

        protected override IEnumerable<Cart> ApplyFilters(IEnumerable<Cart> query, CartSearchObject? search)
        {
            if (search?.UserId.HasValue == true)
            {
                query = query.Where(o => o.UserId == search.UserId.Value);
            }

            return query;
        }

        public async Task ClearCart(int id)
        {
            var entity = await _dbContext.Carts.Include(c => c.CartItems).Where(c => c.Id == id).FirstOrDefaultAsync();

            if (entity == null)
                throw new KeyNotFoundException($"{typeof(Cart).Name} with id {id} not found.");

            _dbContext.Set<CartEventIB220188>().Add(new CartEventIB220188
            {
                CartId = entity.Id,
                UserId = entity.UserId,
                EventType = Model.EventType.CiscenjeKorpe,
            });

            foreach (var item in entity.CartItems)
            {
                _dbContext.Set<CartItem>().Remove(item);
            }

            await _dbContext.SaveChangesAsync();
        }

        public async Task<CartResponse> GetByUserId(int userId)
        {
            var entity = await _dbContext.Carts.Include(c => c.CartItems).ThenInclude(ci => ci.Product).Where(c => c.UserId == userId).FirstOrDefaultAsync();

            if (entity == null)
                return null;

            return new CartResponse
            {
                Id = entity.Id,
                UserId = entity.UserId,
                SessionId = entity.SessionId,
                CreatedAt = entity.CreatedAt,
                UpdatedAt = entity.UpdatedAt,
                CartItems = entity.CartItems.Select(ci => new CartItemResponse
                {
                    Id = ci.Id,
                    CartId = ci.CartId,
                    ProductId = ci.ProductId,
                    Quantity = ci.Quantity,
                    AddedAt = ci.AddedAt,
                    UpdatedAt = ci.UpdatedAt,
                    ProductName = ci.Product.Name,
                    ProductPrice = ci.Product.Price
                }).ToList()
            };
        }
    }
}
