using Azure;
using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services.Database;
using FluentValidation;
using FluentValidation.Results;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services
{
    public class CartItemService : BaseCRUDService<CartItem, CartItemResponse, CartItemSearchObject, CartItemUpsertRequest, CartItemUpsertRequest>, ICartItemService
    {
        private readonly IAuthenticatedUserAccessor _userAccessor;

        public CartItemService(ECommerceDbContext dbContext, IMapper mapper, IAuthenticatedUserAccessor userAccessor, IValidator<CartItemUpsertRequest> upsertValidator)
            : base(dbContext, mapper, upsertValidator, upsertValidator)
        {
            _userAccessor = userAccessor;
        }

        protected override async Task<IQueryable<CartItem>> IncludeRelatedEntitiesAsync(
        CartItemSearchObject? search,
        IQueryable<CartItem> query = null!)
        {
            return await Task.FromResult(query.Include(o => o.Product).Include(o => o.Cart));
        }

        protected override IEnumerable<CartItem> ApplyFilters(IEnumerable<CartItem> query, CartItemSearchObject? search)
        {
            if (search?.CartId.HasValue == true)
            {
                query = query.Where(o => o.CartId == search.CartId.Value);
            }

            if (search?.ProductId.HasValue == true)
            {
                query = query.Where(o => o.ProductId == search.ProductId.Value);
            }

            return query;
        }

        public virtual async Task<CartItemResponse> InsertAsync(CartItemUpsertRequest request)
        {
            var validationResult = await _insertValidator.ValidateAsync(request);
            if (validationResult.IsValid == false)
            {
                var errors = validationResult.Errors.Select(e => _mapper.Map<ValidationFailure>(e));
                throw new ValidationException(errors);
            }

            var entity = MapInsertRequestToEntity(request);

            // Set the Id property
            var entityType = entity.GetType();
            var idProperty = entityType.GetProperty("Id");
            //idProperty?.SetValue(entity, GenerateNewId());

            // Set CreatedAt if exists
            var createdAtProperty = entityType.GetProperty("CreatedAt");
            if (createdAtProperty?.CanWrite == true)
            {
                createdAtProperty.SetValue(entity, DateTime.UtcNow);
            }

            var cart = await _dbContext.Carts.Include(c => c.User).Where(c => c.Id == request.CartId).FirstOrDefaultAsync();
            var product = await _dbContext.Products.Where(p => p.Id == request.ProductId).FirstOrDefaultAsync();

            _dbContext.Set<CartItem>().Add(entity);
            await _dbContext.SaveChangesAsync();

            if (cart != null && product != null)
            {
                _dbContext.Set<CartEventIB220188>().Add(new CartEventIB220188
                {
                    CartId = entity.CartId,
                    CartItemId = entity.Id,
                    UserId = cart.UserId,
                    EventType = Model.EventType.DodavanjeProizvoda,
                    ProductName = product.Name,
                    Price = product.Price,
                    OldQuantity = entity.Quantity
                });
            }
            await _dbContext.SaveChangesAsync();

            return new CartItemResponse
            {
                Id = entity.Id,
                CartId = entity.CartId,
                ProductId = entity.ProductId,
                ProductName = product!.Name,
                ProductPrice = product!.Price,
                Quantity = entity.Quantity,
                AddedAt = entity.AddedAt,
                UpdatedAt = entity.UpdatedAt
            };
        }

        public override async Task<CartItemResponse> UpdateAsync(int id, CartItemUpsertRequest request)
        {
            var validationResult = await _updateValidator.ValidateAsync(request);
            if (validationResult.IsValid == false)
            {
                var errors = validationResult.Errors.Select(e => _mapper.Map<ValidationFailure>(e));
                throw new FluentValidation.ValidationException(errors);
            }


            var entity = this._dbContext.Set<CartItem>().Find(id);

            if (entity == null)
                throw new KeyNotFoundException($"{typeof(CartItem).Name} with id {id} not found.");

            var oldQuantity = entity.Quantity;

            MapUpdateRequestToEntity(request, entity);

            // Update the UpdatedAt timestamp
            var updatedAtProperty = entity.GetType().GetProperty("UpdatedAt");
            if (updatedAtProperty?.CanWrite == true)
            {
                updatedAtProperty.SetValue(entity, DateTime.UtcNow);
            }

            await this._dbContext.SaveChangesAsync();

            var cart = await _dbContext.Carts.Include(c => c.User).Where(c => c.Id == request.CartId).FirstOrDefaultAsync();
            var product = await _dbContext.Products.Where(p => p.Id == request.ProductId).FirstOrDefaultAsync();

            if (cart != null && product != null)
            {
                _dbContext.Set<CartEventIB220188>().Add(new CartEventIB220188
                {
                    CartId = entity.CartId,
                    CartItemId = entity.Id,
                    UserId = cart.UserId,
                    EventType = Model.EventType.PromjenaKolicine,
                    ProductName = product.Name,
                    Price = product.Price,
                    OldQuantity = oldQuantity,
                    NewQuantity = entity.Quantity
                });
            }
            await this._dbContext.SaveChangesAsync();

            return new CartItemResponse
            {
                Id = entity.Id,
                CartId = entity.CartId,
                ProductId = entity.ProductId,
                ProductName = product!.Name,
                ProductPrice = product!.Price,
                Quantity = entity.Quantity,
                AddedAt = entity.AddedAt,
                UpdatedAt = entity.UpdatedAt
            };
        }

        public override async Task DeleteAsync(int id)
        {
            var entity = await _dbContext.CartItems.Include(c => c.Cart).Include(c => c.Product)
                .Where(c => c.Id == id).FirstOrDefaultAsync();

            if (entity == null)
                throw new KeyNotFoundException($"{typeof(CartItem).Name} with id {id} not found.");

            _dbContext.Set<CartEventIB220188>().Add(new CartEventIB220188
            {
                CartId = entity.CartId,
                CartItemId = entity.Id,
                UserId = entity.Cart.UserId,
                EventType = Model.EventType.UklanjanjeProizvoda,
                ProductName = entity.Product.Name,
                Price = entity.Product.Price,
                OldQuantity = entity.Quantity
            });

            this._dbContext.Set<CartItem>().Remove(entity);
            await this._dbContext.SaveChangesAsync();
        }

        public virtual async Task<CartItemResponse> GetByIdAsync(int id)
        {
            var entity = await _dbContext.CartItems.Include(c => c.Product).Where(c => c.Id == id).FirstOrDefaultAsync();
            if (entity == null)
            {
                throw new KeyNotFoundException($"{typeof(CartItem).Name} with id {id} not found.");
            }

            return new CartItemResponse
            {
                Id = entity.Id,
                CartId = entity.CartId,
                ProductId = entity.ProductId,
                ProductName = entity.Product.Name,
                ProductPrice = entity.Product.Price,
                Quantity = entity.Quantity,
                AddedAt = entity.AddedAt,
                UpdatedAt = entity.UpdatedAt
            };
        }
    }
}
